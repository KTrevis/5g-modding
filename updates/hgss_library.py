"""Generate the shared desktop/mobile library recipe from verified local IPKJ data."""
from functools import lru_cache
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scenario/heartgold"))


def groups(raw):
    import audio_library
    import nitro3d
    import sprite_library
    import ndspy.narc

    @lru_cache(None)
    def files(name):
        return list(map(bytes, ndspy.narc.NARC((raw / name).read_bytes()).files))

    # Each unchanged Nitro or SDAT resource is just a reference into a local file.
    for module in (nitro3d, audio_library):
        archives = {}
        for name, archive, start, size in module.iter_ranges(raw):
            archives.setdefault(str(archive), []).append((name, start, size))
        for archive, spans in sorted(archives.items()):
            yield [archive], spans, None
        yield [], [], module.metadata(raw)

    yield ["a/2/4/3", "a/2/4/4"], [], nitro3d.extra_assets(raw)
    yield ["a/0/8/1", "a/0/5/8", "a/1/0/9"], [], dict(sprite_library.generate(files))


def build(dest, export=None):
    import bsdiff4.core
    import source

    raw = ROOT / "extract/heartgold/raw"
    if (raw / "source.sha256").read_text().strip() != source.IPKJ:
        raise ValueError("Invalid HeartGold cache")
    index = []
    seen = set()
    with zipfile.ZipFile(dest, "w", zipfile.ZIP_DEFLATED) as out:
        for archives, spans, generated in groups(raw):
            inputs = [(name, (raw / name).read_bytes()) for name in archives]
            base = b"".join(data for _, data in inputs)
            blob = None
            if generated:
                buffer = bytearray()
                for name, data in sorted(generated.items()):
                    spans.append((name, len(buffer), len(data)))
                    buffer.extend(data)
                buffer = bytes(buffer)
                blob = f"group-{len(index)}"
                if archives:
                    control, diff, extra = bsdiff4.core.diff(base, buffer)
                    if bsdiff4.core.patch(base, control, diff, extra) != buffer:
                        raise ValueError("Invalid HGSS conversion")
                    out.writestr(blob, struct.pack("<II", len(control), len(diff)) + control + diff + extra)
                else:
                    out.writestr(blob, buffer)
            else:
                buffer = base
            rows = []
            for name, start, size in spans:
                if (name.lower() in seen or name.startswith("/") or ".." in name.split("/")
                        or start < 0 or size < 0 or start + size > len(buffer)):
                    raise ValueError(f"Invalid HGSS asset {name}")
                seen.add(name.lower())
                data = buffer[start:start + size]
                rows.append((name, start, size, sha256(data).hexdigest()))
                if export:
                    path = export / name
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_bytes(data)
            index.append(dict(inputs=[(name, sha256(data).hexdigest()) for name, data in inputs],
                              blob=blob, files=rows))
        out.writestr("library.json", json.dumps(index, separators=(",", ":")))


if __name__ == "__main__":
    build(Path(sys.argv[1]), Path(sys.argv[2]) if len(sys.argv) > 2 else None)
