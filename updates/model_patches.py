"""Generate overrides of compiled Kenon members and portable IPKJ assets."""
import argparse
import json
from hashlib import sha256
from pathlib import Path
import re
import struct
import sys
import tempfile
import zlib

ROOT = Path(__file__).resolve().parents[1]
PREFIX = "mods/kanto/hgss-patches/"
DIRECTORY = "assets/heartgold/map-patches"
ASSETS = "assets/heartgold/asset-patches"
AUDIO = "wb_sound_data.sdat/hgss.txt"


def asset(name):
    return re.fullmatch(
        r"hgss/(overworld/[0-9]+[.]png|(battle|vs)/[0-9]+/[0-9]+|3d/[a-zA-Z0-9_./-]+[.]nsb[a-z]{2})",
        name,
    ) and ".." not in name.split("/")


def portraits(root):
    path = root / "eidos/launcher/src-tauri/src/heartgold.sha256"
    for line in path.read_text().splitlines():
        digest, member = line.split("  ")
        if re.fullmatch(r"a/(0/7/2|1/8/0)/[0-9]+", member):
            yield member, bytes.fromhex(digest)


def delta(source, target):
    import bsdiff4.core
    control, diff, extra = bsdiff4.core.diff(source, target)
    if not target or bsdiff4.core.patch(source, control, diff, extra) != target:
        raise ValueError("Invalid asset delta")
    header = sha256(source).digest() + sha256(target).digest() + struct.pack("<II", len(control), len(diff))
    return zlib.compress(header + control + diff + extra, 9)


def generate_assets(root, modified):
    """Compare sparse edits to a pristine library rebuilt from local data."""
    import hgss_library
    changes = {}
    imported = dict(portraits(root))
    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp) / "HGSS"
        hgss_library.build(Path(tmp) / "recipe.zip", base)
        for path in sorted(modified.rglob("*")):
            if path.is_dir():
                continue
            name = path.relative_to(modified).as_posix()
            if path.is_symlink():
                raise ValueError(f"Unexpected symlink {name}")
            if name in imported:
                source = (root / "extract/heartgold/kanto/mods/kanto" / name).read_bytes()
                if sha256(source).digest() != imported[name]:
                    raise ValueError(f"Stale portrait {name}")
            elif asset(name) and (base / name).is_file():
                source = (base / name).read_bytes()
            else:
                raise ValueError(f"Unknown HGSS asset {name}")
            target = path.read_bytes()
            if target != source:
                changes[name + ".delta"] = delta(source, target)
    return save(root / ASSETS, changes)


def packs(root):
    # WebAssembly generators extend these packs. A delta would replace their output.
    jobs = json.loads((root / "updates/generators/recipes.json").read_text()).values()
    generated = {job["output"] for job in jobs}
    for line in (root / "assets/heartgold/packs.sha256").read_text().splitlines():
        digest, member = line.split("  ")
        if re.fullmatch(r"a/(0/0/8|0/1/4|0/4/9|0/6/9|1/7/6|2/2/9)/[0-9]+", member) and member not in generated:
            yield member, bytes.fromhex(digest)


def generate(root, compiled):
    """Compare a full second compilation with the unmodified client baseline."""
    changes = {}
    for member, expected in packs(root):
        source = (root / "extract/heartgold/kanto/mods/kanto" / member).read_bytes()
        if sha256(source).digest() != expected:
            raise ValueError(f"Stale IPKJ baseline for {member}. Run ./scripts/assets/game-assets prepare")
        target = (compiled / member).read_bytes()
        if target == source:
            continue
        changes[member + ".delta"] = delta(source, target)
    return save(root / DIRECTORY, changes)


def save(folder, changes):
    folder.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=folder.parent) as tmp:
        stage = Path(tmp) / "patch"
        for name, blob in changes.items():
            dest = folder / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            stage.write_bytes(blob)
            stage.replace(dest)
        for old in folder.rglob("*.delta"):
            if old.relative_to(folder).as_posix() not in changes:
                old.unlink()
    return len(changes)


def package_files(root):
    """Only the signed maps list activates deltas."""
    config = root / "mods/kanto" / AUDIO
    if config.is_file():
        if config.resolve() != config:
            raise ValueError("Linked HGSS audio configuration")
        text = config.read_bytes()
        text.decode("utf-8")
        if b"\0" in text:
            raise ValueError("Invalid HGSS audio configuration")
        yield f"{PREFIX}{AUDIO}.{sha256(text).hexdigest()}", text
    for folder in (root / DIRECTORY, root / ASSETS):
        if not folder.exists():
            continue
        allowed = dict(packs(root) if folder == root / DIRECTORY else portraits(root))
        for path in sorted(folder.rglob("*.delta")):
            name = path.relative_to(folder).with_suffix("").as_posix()
            valid = name in allowed or (folder == root / ASSETS and asset(name))
            if not valid or path.resolve() != path:
                raise ValueError(f"Unexpected asset patch: {path}")
            payload = zlib.decompress(path.read_bytes())
            if len(payload) < 72 or (name in allowed and payload[:32] != allowed[name]):
                raise ValueError(f"Rebuild asset patch for {name} against current baseline")
            yield f"{PREFIX}{name}.{sha256(payload).hexdigest()}", payload


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiled", type=Path, help="mod directory from a separate kenon-map compile")
    parser.add_argument("--assets", action="store_true", help="sparse folder of HGSS library edits")
    args = parser.parse_args()
    if not args.compiled.is_dir():
        parser.error("Expected an existing directory")
    sys.path.insert(0, str(ROOT / "assets/heartgold"))
    import cache
    import os
    python = cache.python()
    if Path(sys.prefix) != python.parent.parent:
        os.execv(python, [str(python), __file__, *sys.argv[1:]])
    if args.assets:
        print(f"{generate_assets(ROOT, args.compiled)} asset patches in {ASSETS}")
    else:
        print(f"{generate(ROOT, args.compiled)} model patches in {DIRECTORY}")
