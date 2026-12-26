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


def extract(path, out, black, compiler):
    if not path.is_file() or path.stat().st_size != 134217728:
        raise SystemExit(2)
    try:
        rom = source.load(path)
    except ValueError:
        raise SystemExit(2) from None

    @lru_cache(None)
    def files(name):
        return list(map(bytes, ndspy.narc.NARC(rom.getFileByName(name)).files))

    with TemporaryDirectory() as tmp:
        work = Path(tmp)
        rebuild.models(files, work)
        rebuild.sprites(files, work)
        packs.compile_maps(work, out, compiler, black)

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
