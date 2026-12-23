"""Rebuild native music from the French HeartGold ROM. Requires ndspy 4.2."""
import csv
from pathlib import Path
import struct
import sys
import zipfile

import ndspy.rom
import ndspy.soundArchive

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ARCHIVE = ROOT / "mods/kanto/wb_sound_data.sdat"
LIB = ARCHIVE / "hgss"


def extract(path):
    if zipfile.is_zipfile(path):
        with zipfile.ZipFile(path) as source:
            name, = [n for n in source.namelist() if n.lower().endswith(".nds")]
            rom = ndspy.rom.NintendoDSRom(source.read(name))
    else:
        rom = ndspy.rom.NintendoDSRom.fromFile(path)
    if rom.idCode != b"IPKF":
        raise ValueError("Expected French HeartGold (IPKF)")
    data = rom.getFileByName("data/sound/gs_sound_data.sdat")
    sound = ndspy.soundArchive.SDAT(data)
    info, _, fat = struct.unpack_from("<III", data, 24)

    # Read original files directly so even unused instruments survive unchanged.
    def export(kind, index, ext):
        table = info + struct.unpack_from("<I", data, info + 8 + 4 * kind)[0]
        entry = info + struct.unpack_from("<I", data, table + 4 + 4 * index)[0]
        file_id, = struct.unpack_from("<H", data, entry)
        start, size = struct.unpack_from("<II", data, fat + 12 + file_id * 16)
        raw = data[start:start + size]
        assert raw[:4] == ext.upper().encode()
        (LIB / f"{index}.{ext}").write_bytes(raw)

    LIB.mkdir(exist_ok=True)
    banks = set()
    with (HERE / "hgss.csv").open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow("hgss,name,bank,waves,volume,cpr,ppr,player".split(","))
        # Entire BGM block, including test, silence and end entries.
        for i in range(1000, 1362):
            name, seq = sound.sequences[i]
            export(0, i, "sseq")
            banks.add(seq.bankID)
            waves = sound.banks[seq.bankID][1].waveArchiveIDs
            writer.writerow([i, name, seq.bankID, " ".join(map(str, waves)), seq.volume,
                             seq.channelPressure, seq.polyphonicPressure, seq.playerID])
    waves = set()
    for bank in banks:
        export(2, bank, "sbnk")
        waves.update(sound.banks[bank][1].waveArchiveIDs)
    for wave in waves:
        export(3, wave, "swar")


if __name__ == "__main__":
    extract(sys.argv[1])
