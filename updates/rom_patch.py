"""Compile the offline IPKJ recipe from the publisher's verified local cache.

Use NitroFS file IDs, not physical addresses. Unmodified SDAT members are
range references only. Converted resources use the same BSDiff primitive
as the desktop converter, with ZIP compression instead of three bzip streams.
"""
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys
import zipfile

import bsdiff4.core
import heartgold_index

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scenario/heartgold"))
import source


def compile_patch(dest):
    raw = ROOT / "extract/heartgold/raw"
    converted = ROOT / "extract/heartgold/kanto/mods/kanto"
    if (raw / "source.sha256").read_text().strip() != source.IPKJ:
        raise ValueError("Expected the Japanese HeartGold cache")
    ids = {e["path"]: e["id"] for e in json.loads((raw / "files.json").read_bytes())}
    sound = "data/sound/gs_sound_data.sdat"
    sdat = (raw / sound).read_bytes()
    groups = {
        "graphics": ["a/0/4/0", "a/0/4/4", "a/0/6/5", "a/0/8/1", "a/1/0/6", "a/1/4/8"],
        "trainers": ["a/0/5/8", "a/1/0/9"],
        "casino": ["a/1/2/7"],
        "sound": [sound],
    }
    buffers = {name: bytearray() for name in groups}
    files, offsets = {}, {}
    manifests = [ROOT / "eidos/launcher/src-tauri/src/heartgold.sha256",
                 ROOT / "scenario/heartgold/packs.sha256"]
    for manifest in manifests:
        for line in manifest.read_text().splitlines():
            digest, name = line.split("  ")
            data = (converted / name).read_bytes()
            if sha256(data).hexdigest() != digest or name in files:
                raise ValueError(f"Stale or duplicate HeartGold output - {name}")
            if digest not in offsets:
                if name.startswith("wb_sound_data.sdat/"):
                    group = "sound"
                    start = sdat.find(data)
                    if start >= 0:
                        offsets[digest] = ("sdat", start)
                    elif "/hgss/" in name:
                        raise ValueError(f"Expected original SDAT member - {name}")
                elif name.startswith("slot_"):
                    group = "casino"
                elif name.startswith(("a/0/7/2/", "a/1/8/0/", "kanto.leaders")):
                    group = "trainers"
                else:
                    group = "graphics"
                if digest not in offsets:
                    offsets[digest] = (group, len(buffers[group]))
                    buffers[group].extend(data)
            files[name] = (*offsets[digest], len(data), digest)

    with zipfile.ZipFile(dest, "w", zipfile.ZIP_DEFLATED) as out:
        out.writestr("files.json", heartgold_index.build(raw))
        sources = {}
        for group, names in groups.items():
            base = b"".join((raw / name).read_bytes() for name in names)
            sources[group] = [ids[name] for name in names]
            ctrl, diff, extra = bsdiff4.core.diff(base, bytes(buffers[group]))
            if not diff:
                raise ValueError(f"No source matches for {group}")
            # BSDiff's signed magnitude seek is decoded by the portable installer.
            out.writestr(group, struct.pack("<II", len(ctrl), len(diff)) + ctrl + diff + extra)
        out.writestr("index.json", json.dumps(dict(sha256=source.IPKJ, sources=sources, files=files)))


if __name__ == "__main__":
    compile_patch(Path(sys.argv[1]))
