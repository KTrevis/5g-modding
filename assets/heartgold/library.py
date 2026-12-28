"""Rebuild the legacy reference ZIP from the local NitroFS extraction."""
import csv
import json
from pathlib import Path
import sys
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

import ndspy.narc
from portraits import decompress_lz11


def export(raw, destination):
    with Path(__file__).with_name("library.tsv").open() as stream:
        index = [dict(source=r["source"], member=int(r["member"]), offset=int(r["offset"]),
                      file=r["file"], name=r["name"]) for r in csv.DictReader(stream, delimiter="\t")]
    destination.parent.mkdir(exist_ok=True, parents=True)
    with ZipFile(destination, "x") as archive:
        previous = None
        for row in index:
            if row["file"] in archive.NameToInfo:
                continue
            if row["source"] != previous:
                previous = row["source"]
                data = (raw / previous).read_bytes()
                bank = ndspy.narc.NARC(data).files if data.startswith(b"NARC") else [data]
            member = bank[row["member"]]
            if member[0] == 17:
                member = decompress_lz11(member)
            start = row["offset"]
            length = int.from_bytes(member[start+8:start+12], "little")
            if not length or start + length > len(member):
                raise ValueError(f"Invalid Nitro resource: {row['file']}")
            archive.writestr(ZipInfo(row["file"]), member[start:start+length], ZIP_DEFLATED)
        archive.writestr(ZipInfo("index.json"), json.dumps(index, indent=2), ZIP_DEFLATED)


if __name__ == "__main__":
    export(Path(sys.argv[1]), Path(sys.argv[2]))
