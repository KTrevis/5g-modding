"""Index local IPKJ SDAT files for the additive Eidos audio layer.

Physical members are shared by several logical entries. The entry's INFO
index, never its FAT file ID or its eventual ID in Black, identifies it.
"""

from pathlib import Path
from struct import unpack_from


ARCHIVES = (
    ("gs", "data/sound/gs_sound_data.sdat", ""),
    ("pbr", "pbr/sound_data.sdat", "PBR_"),
)
DIRECTORY = "wb_sound_data.sdat"
KINDS = {b"SSEQ": "sseq", b"SBNK": "sbnk", b"SWAR": "swar"}


def _members(data):
    if len(data) < 64 or data[:4] != b"SDAT":
        raise ValueError("Invalid SDAT")
    fat, = unpack_from("<I", data, 32)
    if fat + 12 > len(data):
        raise ValueError("Missing SDAT file table")
    count, = unpack_from("<I", data, fat + 8)
    if data[fat:fat + 4] != b"FAT " or fat + 12 + count * 16 > len(data):
        raise ValueError("Invalid SDAT file table")
    for number in range(count):
        start, size = unpack_from("<II", data, fat + 12 + 16 * number)
        kind = KINDS.get(data[start:start + 4])
        if not kind or size < 4 or start + size > len(data):
            raise ValueError(f"Unsupported audio file {number}")
        yield f"{number}.{kind}", start, size


def iter_ranges(raw: Path):
    for folder, archive, _ in ARCHIVES:
        for name, start, size in _members((raw / archive).read_bytes()):
            yield f"{DIRECTORY}/{folder}/{name}", archive, start, size


def _records(data, kind):
    info, = unpack_from("<I", data, 24)
    rel, = unpack_from("<I", data, info + 8 + 4 * kind)
    table = info + rel
    count, = unpack_from("<I", data, table)
    if not rel or table + 4 + 4 * count > len(data):
        raise ValueError("Invalid SDAT record table")
    for i, offset in enumerate(unpack_from(f"<{count}I", data, table + 4)):
        if offset:
            yield i, info + offset


def _declarations(folder, prefix, data):
    files = [member[0] for member in _members(data)]
    waves = set()
    banks = set()

    def file(offset, ext):
        index, = unpack_from("<I", data, offset)
        if index >= len(files) or files[index] != f"{index}.{ext}":
            raise ValueError(f"Unexpected {ext} file ID {index}")
        return f"{folder}/{files[index]}"

    for i, offset in _records(data, 3):
        waves.add(i)
        yield f"wavarc {prefix}WAVE_{i} = {file(offset, 'swar')}"
    for i, offset in _records(data, 2):
        refs = list(unpack_from("<4H", data, offset + 4))
        while refs and refs[-1] == 65535:
            refs.pop()
        if not refs or not waves.issuperset(refs):
            raise ValueError(f"Invalid wave reference in bank {i}")
        banks.add(i)
        names = ",".join(f"{prefix}WAVE_{n}" for n in refs)
        yield f"bank {prefix}BANK_{i} = {file(offset, 'sbnk')} wavarc={names}"
    for i, offset in _records(data, 0):
        bank, volume, cpr, ppr, player = unpack_from("<HBBBB", data, offset + 4)
        if bank not in banks or max(volume, cpr, ppr) > 127 or player > 7:
            raise ValueError(f"Invalid sequence {i}")
        # Black uses player 0 for field music, and 1..5 for effects.
        # IPKJ puts field music on 1/7, fanfares on 2 and effects on 3..6.
        slot = (1, 0, 5, 1, 2, 3, 4, 0)[player]
        yield (f"seq {prefix}SEQ_{i} = {file(offset, 'sseq')} bank={prefix}BANK_{bank}"
               f" volume={volume} cpr={cpr} ppr={ppr} player={slot}")


def metadata(raw: Path) -> dict[str, bytes]:
    lines = []
    for folder, archive, prefix in ARCHIVES:
        lines.extend(_declarations(folder, prefix, (raw / archive).read_bytes()))
    return {f"{DIRECTORY}/sdat.txt": ("\n".join(lines) + "\n").encode("ascii")}
