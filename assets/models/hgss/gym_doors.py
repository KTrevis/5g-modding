"""Rebuild the two Kanto gym doors with HGSS's two-leaf gym rig."""
from pathlib import Path
from struct import pack_into, unpack_from
from zipfile import ZipFile

ROOT = Path(__file__).parent


def split_door(source, rig):
    # Both Kanto models have the same two quad strips in one display list.
    # End the first strip without starting the second. Give the second its
    # own BEGIN, white vertex colour and explicit XYZ (no inherited depth).
    left = bytearray(source[0x1A8:0x1F8])
    assert left[-12:] == bytes.fromhex("22 25 41 40 00000000 56ea5648")
    left[-9] = 0
    right = bytearray(source[0x1A8:0x1B0] + source[0x200:0x204] + source[0x1B4:0x1B8]
             + source[0x204:0x208] + bytes(4) + bytes.fromhex("22 25 00 00")
             + source[0x208:0x244])

    # Black rotates each leaf about the vertical axis behind the glass.
    # Move the vertices forward by 8 units (512 per unit at scale 8).
    # The facade attachment moves back by the same amount in packs.rs.
    for strip, depths in ((left, (0x14, 0x40)), (right, (0x14, 0x30))):
        for at in depths:
            z, = unpack_from("<h", strip, at)
            assert z in (0, 0x800)
            pack_into("<h", strip, at, z + 0x1000)

    # Keep Kanto's name, bounds, scale, material and texture. Member 269
    # binds shape 0 to the left node and shape 1 to the right node.
    out = bytearray(rig[:0x21C])
    out[0x20:0x48] = source[0x20:0x48]
    out[0x64:0x88] = source[0x64:0x88]
    pack_into("<h", out, 0x78, 0x1000)  # bounding box minimum Z
    out[0x110:0x1BC] = source[0xC4:0x170]
    for record, strip in zip((0x1FC, 0x20C), (left, right)):
        pack_into("<II", out, record + 8, len(out) - record, len(strip))
        out.extend(strip)
    for offset, base in ((0x14, 0), (0x1C, 0x18), (0x48, 0x48), (0x58, 0x48)):
        pack_into("<I", out, offset, len(out) - base)
    out.extend(source[0x244:])
    pack_into("<I", out, 8, len(out))
    return out


if __name__ == "__main__":
    with ZipFile(ROOT / "heartgold-jp.zip") as archive:
        rig = archive.read("field/269_gym_door00.nsbmd")
        for member, name in [(16, "gym_door"), (220, "gym_door_kn")]:
            source = archive.read(f"field/{member}_{name}.nsbmd")
            (ROOT / f"field/{member}.nsbmd").write_bytes(split_door(source, rig))

    # The shipped Kanto pack retains Black's native Center door (local ID 93).
    pack = (ROOT.parents[2] / "mods/kanto/a/2/2/9/73").read_bytes()
    count, = unpack_from("<H", pack, 2)
    offsets = unpack_from(f"<{count + 1}I", pack, 4)
    door = next(pack[a:b] for a, b in zip(offsets, offsets[1:])
                if unpack_from("<H", pack, a)[0] == 93)
    for slot, name in enumerate(("door_pc_op", "door_pc_cl")):
        start = 16 + unpack_from("<I", door, 20 + 4 * slot)[0]
        size, = unpack_from("<I", door, start + 8)
        clip = door[start:start + size]
        assert clip[:4] == b"BCA0" and clip[52:68].rstrip(b"\0") == name.encode()
        (ROOT / f"field/{name}.nsbca").write_bytes(clip)
