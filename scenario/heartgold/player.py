"""Offline converter for the Eidos launcher. Write only to a fresh staging directory."""
from functools import lru_cache
from pathlib import Path
import sys
import ndspy.narc
import portraits
import source
import rebuild
import packs
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
sys.path.extend(str(HERE.parent / folder) for folder in ("casino", "music"))
import import_hg
from import_hgss import export_music


class Library(source.Extracted):
    """Verified portable cache with member IDs from the bundled NitroFS index."""
    def __init__(self, path, index):
        super().__init__(path)
        self.members = {item["path"]: item["members"] for item in index if "members" in item}

    def member(self, archive, member):
        offset, size = self.members[archive][member]
        with (self.path / archive).open("rb") as stream:
            stream.seek(offset)
            data = stream.read(size)
        if len(data) != size:
            raise ValueError(f"Truncated {archive} member {member}")
        return data


def extract(path, out, black, compiler):
    if isinstance(path, Library):
        rom = path
    else:
        if not path.is_file() or path.stat().st_size != 134217728:
            raise SystemExit(2)
        try:
            rom = source.load(path)
        except ValueError:
            raise SystemExit(2) from None

    @lru_cache(None)
    def files(name):
        data = rom.getFileByName(name)
        if isinstance(rom, Library):
            return [data[start:start+size] for start, size in rom.members[name]]
        return list(map(bytes, ndspy.narc.NARC(data).files))

    with TemporaryDirectory() as tmp:
        work = Path(tmp)
        rebuild.models(files, work)
        rebuild.sprites(files, work)
        packs.compile_maps(work, out, compiler, black, rom.path if isinstance(rom, Library) else None)

    for filename, data in portraits.generate(files):
        target = out / filename.relative_to("mods/kanto")
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
    (out / "kanto.leaders").write_bytes(portraits.leader_faces(out / "a/1/8/0"))
    catalog = out / "hgss.csv"
    export_music(rom, out / "wb_sound_data.sdat", catalog)
    catalog.unlink()
    import_hg.export_casino(rom, out, update_manifest=False)


if __name__ == "__main__":
    extract(*map(Path, sys.argv[1:]))
