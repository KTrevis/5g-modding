"""Export the private compiler inputs once, then restore them on clean runners."""
from contextlib import ExitStack
import hashlib
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

from native import ROOT, deploy_home, import_recipes, rom_tables

sys.path.insert(0, str(ROOT / "assets/heartgold"))
import cache


def fingerprint():
    paths = ["aletheia/tools/gendata.py", "updates/rom_patch.py", "updates/hgss_library.py",
             "updates/heartgold_index.py", "eidos/launcher/src-tauri/src/heartgold.sha256",
             "assets/heartgold/packs.sha256", "eidos/web/prepare_import.py", "wiki/scripts/sprites.py",
             "aletheia/tools/assets/rig.py"]
    digest = hashlib.sha256()
    for path in sorted([ROOT / p for p in paths] + list((ROOT / "assets/heartgold").glob("*.py"))):
        digest.update(path.read_bytes())
    return digest.hexdigest()


def export(dest):
    if os.getenv("KANTO_INPUTS"):
        raise ValueError("Export from a local checkout with game assets")
    subprocess.run([ROOT / "scripts/assets/game-assets", "prepare"], check=True)
    subprocess.run(["node", ROOT / "wiki/scripts/encounters.mjs"], check=True)
    rom_tables(cache.DATA.parent)
    import gendata
    with tempfile.TemporaryDirectory() as tmp, zipfile.ZipFile(dest, "w", zipfile.ZIP_DEFLATED) as z:
        work = Path(tmp)
        import_recipes(z, work)
        subprocess.run([cache.python(), ROOT / "eidos/web/prepare_import.py", "--export", work], check=True)
        for name in ("web.json", "graphics", "casino", "sound", "trainers", "overworld"):
            if (work / name).exists():
                z.write(work / name, name)
        for name, (_, _, region) in gendata.SPECS.items():
            if region != "twl":
                z.write(Path(gendata.OUT_DIR) / (name + ".inc"), name + ".inc")
        z.write(ROOT / "extract/installed.json", "installed.json")
        for name in ("setup-pairs.png", "home.png"):
            path = deploy_home() / "ui" / name
            if path.exists():
                z.write(path, name)
        for path in sorted((ROOT / "wiki/public/sprites").iterdir()):
            if path.stem.isdigit() and path.suffix in (".png", ".gif") and not path.is_symlink():
                z.write(path, "sprite-" + path.name)
        z.writestr("fingerprint", fingerprint())


def restore(raw, dest):
    expected = fingerprint()
    # Keep the flat archive usable by the currently released runner while a
    # new recipe is staged. Only one nested, independently checked set is read.
    with ExitStack() as stack:
        z = stack.enter_context(zipfile.ZipFile(io.BytesIO(raw)))
        candidate = f"inputs-{expected}.zip"
        if z.read("fingerprint").decode() != expected and candidate in z.namelist():
            z = stack.enter_context(zipfile.ZipFile(io.BytesIO(z.read(candidate))))
        if z.read("fingerprint").decode() != expected:
            raise ValueError("Refresh the private inputs with scripts/release/configure")
        for name in z.namelist():
            if Path(name).name != name or name in (".", ".."):
                raise ValueError("Invalid input path")
            if name.startswith("inputs-") and name.endswith(".zip"):
                continue
            folder = dest
            if name.endswith(".inc"):
                folder = ROOT / "aletheia/build/gen"
            elif name == "installed.json":
                folder = ROOT / "extract"
            elif name in ("setup-pairs.png", "home.png"):
                folder = deploy_home() / "ui"
            folder.mkdir(parents=True, exist_ok=True)
            with (folder / name).open("xb") as target, z.open(name) as source:
                shutil.copyfileobj(source, target)


if __name__ == "__main__":
    export(deploy_home() / "ci-inputs.zip")
