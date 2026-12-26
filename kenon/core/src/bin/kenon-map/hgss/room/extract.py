"""Rebuild the indexed indoor sheets from the supplied Japanese HeartGold archive."""

from pathlib import Path
from struct import pack, unpack_from
from zipfile import ZipFile
from zlib import compress, crc32

HERE = Path(__file__).resolve().parent
ARCHIVE = HERE.parents[6] / "scenario/models/hgss/heartgold-jp.zip"

# Kenon suffix, map texture bank member, Nitro texture name.
FLOORS = [
    ("gaz", 51, "ha_j_yuka1"),
    ("gfu", 53, "mg13_r01"),
    ("gve", 49, "mg09_r01"),
    ("gvi", 55, "to_j_yuka2"),
    ("mft", 40, "mft_r01"),
    ("muse", 44, "mm01_r01"),
    ("club", 40, "klv_pt03"),
    ("dep1", 39, "t_d_yuka2"),
    ("dep2", 39, "t_d_yuka4"),
    ("dep3", 39, "t_d_yuka5"),
    ("wood", 27, "grow_yuka1"),
    ("oak", 43, "o_kido_yuka1"),
    ("warm", 25, "01yuka_14"),
    ("straw", 25, "07tatami_04"),
    ("pine", 42, "sn_h_yuka1"),
    ("sand", 40, "res_yuka"),
    ("lilac", 36, "ryuka_a"),
    ("sea", 25, "la_yukaa"),
    ("lab", 39, "r_t_yuka2"),
    ("mart", 27, "fs_yuka01"),
    ("mall", 62, "yuka_dep01_08"),
    ("lobby", 62, "chikayuka_a"),
    ("office", 63, "gpb_f01"),
    ("gate", 63, "gate_f1"),
    ("diner", 42, "re_yuka"),
    ("dojo", 25, "10yuka_01"),
    ("hide", 64, "aj_fl01"),
    ("tower", 47, "tou_yuka_a"),
    ("casino", 36, "ryuka_d"),
    ("ship", 63, "asport_y01"),
    ("gym", 36, "ryuka_b"),
    ("plant", 27, "b2_yuka2"),
    ("power", 44, "kn_c_yuka2"),
]
WALLS = [
    ("gamew", 27, "game_02"),
    ("depw", 39, "t_d_kabe1"),
    ("cream", 25, "03kabe_012"),
    ("blue", 25, "03kabe_15"),
    ("paper", 25, "08kabe_02"),
    ("panel", 43, "red_h_kabe1"),
    ("maple", 42, "mo_kabe"),
    ("steel", 47, "tou_wall_a"),
    ("tile", 48, "home_wall_b"),
    ("shipw", 63, "asport_w01"),
    ("shopw", 62, "kabe_dep01_00"),
    ("labw", 25, "la_walla"),
    ("gatew", 63, "gate_w1"),
    ("hidew", 64, "aji_w01"),
    ("dark", 77, "d15_wall01"),
]
CARPETS = [
    ("gamead", 27, "g_poster2"),
    ("games", 27, "game_01"),
    ("depgr", 39, "t_d_yuka3"),
    ("deppu", 39, "t_d_yuka1"),
    ("depbl", 39, "t_d_yuka6"),
    ("rugred", 36, "rcarpet_a"),
    ("rugblu", 25, "02ragu_11"),
    ("ruggrn", 25, "02ragu_12"),
    ("rugpur", 61, "pokeji_carpet"),
]


def u16(data, at):
    return unpack_from("<H", data, at)[0]


def u32(data, at):
    return unpack_from("<I", data, at)[0]


def records(data, at):
    """Read the fixed-size records and trailing 16-byte names in a Nitro dictionary."""
    sub = at + u16(data, at + 6)
    stride = u16(data, sub)
    names = sub + u16(data, sub + 2)
    result = {}
    for i in range(data[at + 1]):
        start = sub + 4 + i * stride
        name = data[names + 16 * i:names + 16 * (i + 1)].rstrip(b"\0").decode()
        result[name] = data[start:start + stride]
    return result


def texture(data, name, transparent=False):
    # NSBTX has a single TEX0 block. NSBMD embeds it after MDL0.
    offset = 20 if data[:4] == b"BMD0" and u16(data, 14) == 2 else 16
    block = data[u32(data, offset):]
    if block[:4] != b"TEX0":
        raise ValueError(f"{name}: missing texture block")
    entry = records(block, 60)[name]
    palettes = records(block, u32(block, 52))
    palette = palettes.get(name + "_pl") or palettes[name]
    flags = u16(entry, 2)
    width = 8 << (flags >> 4 & 7)
    height = 8 << (flags >> 7 & 7)
    bits = {2: 2, 3: 4}[flags >> 10 & 7]
    if flags & 0x2000 and not transparent and name not in ("g_poster2", "c_bike01"):
        raise ValueError(f"{name}: unexpected transparent colour")
    start = u32(block, 20) + u16(entry, 0) * 8
    indices = bytes(
        block[start + bit // 8] >> (bit % 8) & ((1 << bits) - 1)
        for bit in range(0, width * height * bits, bits)
    )
    colours = u32(block, 56) + u16(palette, 0) * 8
    rgb = bytes(
        round((u16(block, colours + i * 2) >> channel & 31) * 255 / 31)
        for i in range(max(indices) + 1)
        for channel in (0, 5, 10)
    )
    if name == "ha_j_yuka1":
        # The top of the pool sheet fades to the wall. Only the lower
        # turquoise paving repeats across the Cerulean gym floor.
        indices = b"".join(indices[y * width:y * width + 16] for y in range(48, 64))
        width = height = 16
    return width, height, indices, rgb.ljust(48, b"\0")


def chunk(name, body):
    return pack(">I", len(body)) + name + body + pack(">I", crc32(name + body))


def sheet(source, target):
    width, height, indices, palette = source
    # Ground and wall quads restart their UVs on each tile. Keep a whole
    # motif in that rectangle. Rugs use continuous UVs over several tiles.
    w, h = target or (width, height)
    w, h = min(w, width), min(h, height)
    xs = [(2 * (x % w) + 1) * width // (2 * w) for x in range(64)]
    rows = bytearray()
    for y in range(64):
        v = (2 * (y % h) + 1) * height // (2 * h)
        rows.append(0)
        rows.extend(indices[v * width + u] for u in xs)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", pack(">IIBBBBB", 64, 64, 8, 3, 0, 0, 0))
        + chunk(b"PLTE", palette)
        + chunk(b"IDAT", compress(rows, 9))
        + chunk(b"IEND", b"")
    )


def main():
    with ZipFile(ARCHIVE) as archive:
        for entries, size in [(FLOORS, (16, 16)), (WALLS, (16, 32)), (CARPETS, None)]:
            for suffix, member, name in entries:
                data = archive.read(f"a/0/4/4/{member}.nsbtx")
                png = sheet(texture(data, name), size)
                (HERE / f"hg_i_{suffix}.png").write_bytes(png)


if __name__ == "__main__":
    main()
