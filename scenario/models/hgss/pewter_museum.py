"""Build Pewter's east entrance from the supplied HeartGold museum."""

from pathlib import Path
from struct import pack, pack_into, unpack_from
from zipfile import ZipFile

ROOT = Path(__file__).parent


def museum():
    with ZipFile(ROOT / "heartgold-jp.zip") as archive:
        data = bytearray(archive.read("field/293_nbc_msem.nsbmd"))

    # Keep the existing Black adaptation: lit glass and the east wing's
    # front, ridge and shadow brought forward (32, 16 and 32 units).
    data[0x4D0] = 0x81
    for at in (
        0x9B9,
        0x9C7,
        0xA0B,
        0xA27,
        0xC41,
        0xC4B,
        0x1129,
        0x1159,
        0x1163,
        0x1177,
        0x17AF,
        0x17D3,
        0x180D,
        0x181F,
        0x1837,
        0x1B65,
        0x1DCD,
        0x1E59,
        0x1EE5,
        0x21E3,
        0x2451,
        0x2523,
        0x2537,
        0x2577,
        0x258B,
        0x26A7,
        0x26BB,
        0x26EB,
        0x26FF,
        0x27AF,
        0x27BB,
    ):
        data[at] = (data[at] + 16) % 256
    for at in (0x9EF, 0xA13, 0xC57, 0x113F, 0x134B, 0x182B):
        data[at] += 8
    for at in (0x1987, 0x2847):  # VTX_10
        data[at] -= 60

    # End the glass strip after the first window. Resume at the third.
    # Narrow the adjacent masonry to clear the swinging 20-unit leaf.
    for at in (0x19AC, 0x19B8, 0x2880):
        pack_into("<h", data, at, 102 * 128)
    for at in (0x19E0, 0x19E8, 0x28D8, 0x28E0):
        pack_into("<h", data, at, 122 * 128)
    data[0x2884:0x28D0] = pack(
        "<4B4HI", 0x22, 0x25, 0x41, 0x40, 201, 504, 102 * 128, 256, 3
    )

    # Extend polygon1 (the portico stone) with two jambs, a round arch
    # and a stepped cornice. Local X=112 is tile 46. Recess the leaf at Z=17.
    dl = bytearray()

    def quad(points, normal=0x1FF00000, uv=(158, 440, 176, 328)):
        s, t, u, v = uv
        dl.extend(pack("<4BII", 0x40, 0x21, 0, 0, 1, normal))
        for (x, y, z), (a, b) in zip(points, ((s, t), (u, t), (u, v), (s, v))):
            dl.extend(
                pack(
                    "<4B5hxx",
                    0x22,
                    0x23,
                    0,
                    0,
                    a,
                    b,
                    round((112 + x) * 128),
                    round(y * 128),
                    round(z * 128),
                )
            )
        dl.extend(bytes([0x41, 0, 0, 0]))

    def block(left, right, bottom, top, front):
        quad(
            [
                (left, bottom, front),
                (right, bottom, front),
                (right, top, front),
                (left, top, front),
            ]
        )
        quad(
            [
                (left, top, front),
                (right, top, front),
                (right, top, 15),
                (left, top, 15),
            ],
            511 << 10,
        )
        for x, back, face, normal in ((left, 15, front, 512), (right, front, 15, 511)):
            quad(
                [(x, bottom, back), (x, bottom, face), (x, top, face), (x, top, back)],
                normal,
            )

    for left, right in ((-12, -9), (9, 12)):
        block(left, right, 2, 32, 22)
        block(left - 0.5, right + 0.5, 2, 6, 23)
        block(left - 0.5, right + 0.5, 20, 22, 23)
    curve = [
        (-9, 21),
        (-8.3, 24.5),
        (-6.4, 27.4),
        (-3.4, 29.3),
        (0, 30),
        (3.4, 29.3),
        (6.4, 27.4),
        (8.3, 24.5),
        (9, 21),
    ]
    for (x, y), (u, v) in zip(curve, curve[1:]):
        quad([(x, y, 22), (u, v, 22), (u, 32, 22), (x, 32, 22)])
        quad([(x, y, 17), (u, v, 17), (u, v, 22), (x, y, 22)], 512 << 10)
    block(-13, 13, 32, 34, 23)
    block(-14, 14, 34, 36, 24)

    def add(offset, value, fmt="<I"):
        pack_into(fmt, data, offset, unpack_from(fmt, data, offset)[0] + value)

    # Shape offsets are relative to each 16-byte record. TEX0 stays intact.
    for at in (8, 0x14, 0x1C, 0x48, 0x58):
        add(at, len(dl) - 60)
    add(0x85C + 12, -60)
    add(0x7BC + 12, len(dl))
    for shape in range(2, 12):
        add(0x7AC + 16 * shape + 8, len(dl))
    quads = len(dl) // 80
    for at, count in ((0x6C, 4 * quads - 6), (0x6E, quads - 3), (0x72, quads - 3)):
        add(at, count, "<H")
    data[0x1890:0x1890] = dl
    return data


if __name__ == "__main__":
    (ROOT / "field/293.nsbmd").write_bytes(museum())
