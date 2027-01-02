"""Desktop setup. The warm launch path needs only Python's standard library."""
import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CACHE = Path(os.environ.get("KENON_ASSET_CACHE", Path.home() / "Library/Caches/kenon-assets")).resolve()
LOCAL = ROOT / "extract"
DATA = Path(os.environ.get("DATA", Path.home() / "Library/Application Support/eidos/extract/data")).resolve()


def digest(paths):
    h = hashlib.sha256()
    for path in sorted(paths):
        h.update(path.name.encode())
        h.update(path.read_bytes())
    return h.hexdigest()[:20]


def python():
    req = HERE / "requirements.txt"
    env = CACHE / f"python-{sys.version_info.major}.{sys.version_info.minor}-{digest([req])}"
    exe = env / "bin/python"
    if not (env / "installed").exists() or not exe.exists():
        subprocess.run([sys.executable, "-m", "venv", env], check=True)
        subprocess.run([exe, "-m", "pip", "install", "--disable-pip-version-check",
                        "-q", "-r", req], check=True)
        (env / "installed").touch()
    return exe


def link(target, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.is_symlink() and dest.resolve() == target:
        return
    if dest.exists() and not dest.is_symlink():
        raise ValueError(f"Preserved existing local directory: {dest}")
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        staged = Path(tmp) / "link"
        staged.symlink_to(target, target_is_directory=True)
        staged.replace(dest)


def choose_rom():
    if os.environ.get("HEARTGOLD_JP"):
        return Path(os.environ["HEARTGOLD_JP"]).expanduser().resolve()
    if not os.environ.get("EIDOS_WINDOW_HIDDEN") and sys.platform == "darwin":
        prompt = 'POSIX path of (choose file with prompt "Kanto — Select Japanese HeartGold or SoulSilver (.nds)")'
        result = subprocess.run(["osascript", "-e", prompt], capture_output=True, text=True)
        if result.returncode == 0:
            return Path(result.stdout.strip())
    raise ValueError("Select Japanese HeartGold or SoulSilver with ./scripts/assets/game-assets prepare --rom /path/to/game.nds")


def manifest(folder):
    return {str(p.relative_to(folder)): p.stat().st_size for p in folder.rglob("*") if p.is_file()}


def build(dest, generate):
    marker = dest / ".complete.json"
    if marker.is_file():
        try:
            files = json.loads(marker.read_text())
            if files and all((dest / p).stat().st_size == n for p, n in files.items()):
                return
        except (OSError, ValueError):
            pass
    with tempfile.TemporaryDirectory(dir=CACHE) as tmp:
        stage = Path(tmp) / "output"
        generate(stage)
        (stage / marker.name).write_text(json.dumps(manifest(stage)))
        if dest.exists():
            dest.rename(Path(tmp) / "old")
        stage.rename(dest)


def run_generator(name, dest, sources):
    """Run a release generator locally with the host compiler. `sources` maps each input prefix to its folder."""
    import ctypes
    import struct

    folder = ROOT / "updates/generators"
    job = json.loads((folder / "recipes.json").read_text())[name]
    if dest.exists() and hashlib.sha256(dest.read_bytes()).hexdigest() == job["sha256"]:
        return
    with tempfile.TemporaryDirectory() as work:
        lib = Path(work) / f"{name}.so"
        subprocess.run(["cc", "-shared", "-fPIC", folder / f"{job['module']}.c", "-o", lib], check=True)
        src = bytearray()
        for path in job["inputs"]:
            if path.startswith("u32/"):
                archive = struct.pack("<I", int(path.removeprefix("u32/")))
            else:
                prefix = next(p for p in sources if path.startswith(p))
                archive = (sources[prefix] / path.removeprefix(prefix)).read_bytes()
            src.extend(struct.pack("<I", len(archive)))
            src.extend(archive)
            src.extend(bytes(-len(archive) % 4))
        out = ctypes.create_string_buffer(job["limit"])
        size = ctypes.CDLL(str(lib)).generate(bytes(src), len(src), out, len(out))
        if not size or hashlib.sha256(out[:size]).hexdigest() != job["sha256"]:
            raise ValueError(f"Unexpected generator output for {name}")
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=dest.parent, delete=False) as tmp:
            tmp.write(out[:size])
        os.replace(tmp.name, dest)


def followers():
    from black2 import RECIPES
    run_generator("followers", ROOT / "mods/followers" / RECIPES["followers"]["output"], {"black/data/": DATA})


def prepare(rom, black2_rom=None):
    import black2
    import source
    key = hashlib.sha256(json.dumps(black2.JOBS, sort_keys=True).encode()).hexdigest()[:20]
    portrait = CACHE / ("black2-" + black2.ROM["sha256"] + "-" + key)

    def valid(folder):
        return all((folder / name).is_file() and hashlib.sha256((folder / name).read_bytes()).hexdigest() == expected
                   for name, expected in black2.OUTPUTS.items())

    sequel = CACHE / "black2-nitro-v1"
    if not black2_rom and not (sequel / ".complete.json").is_file():
        path = os.environ.get("KANTO_ROM_BLACK2")
        if not path:
            raise ValueError("Run ./scripts/assets/game-assets prepare --black2 /path/to/Black2.nds to cache all NitroFS files")
        black2_rom = Path(path).expanduser()
    if black2_rom or not valid(portrait):
        with tempfile.TemporaryDirectory(dir=CACHE) as tmp:
            stage = Path(tmp) / "portrait"
            raw = Path(tmp) / "nitro" if black2_rom else sequel
            if black2_rom:
                black2.unpack(black2_rom, raw)
            black2.extract(raw, stage)
            if black2_rom:
                (raw / ".complete.json").write_text(json.dumps(manifest(raw)))
                if sequel.exists():
                    sequel.rename(Path(tmp) / "previous")
                raw.rename(sequel)
            if not valid(portrait):
                if portrait.exists():
                    portrait.rename(Path(tmp) / "old")
                stage.rename(portrait)
    link(sequel, LOCAL / "black2/raw")
    overrides = dict.fromkeys(black2.OUTPUTS, portrait)
    raw = CACHE / "ipkj-v1"
    active = LOCAL / "heartgold/raw"
    if not rom and active.is_symlink() and active.resolve().parent == CACHE and active.resolve().is_dir():
        raw = active.resolve()
    if not rom and not (raw / ".complete.json").exists():
        rom = choose_rom()
    if rom:
        digest_rom = hashlib.sha256(rom.read_bytes()).hexdigest()
        # Local variants must never overwrite the publishing reference.
        if digest_rom != source.IPKJ:
            raw = CACHE / ("hgss-" + digest_rom)

    def unpack(stage):
        subprocess.run([python(), HERE / "source.py", rom or choose_rom(), stage], check=True)

    build(raw, unpack)
    link(raw, LOCAL / "heartgold/raw")
    run_generator("intro", ROOT / "mods/kanto/kanto.intro", {"raw/": raw})
    for name, job in black2.RECIPES.items():
        if job["output"].startswith("hgss/overworld/"):
            run_generator(name, ROOT / "mods/kanto" / job["output"], {"raw/": raw})
    if DATA.is_dir():
        followers()
        link(DATA, LOCAL / "black/raw")
    inputs = [HERE / name for name in ("source.py", "library.py", "rebuild.py", "portraits.py", "sprite_library.py", "walking.py", "streets.py", "packs.py")]
    table = ROOT / "mods/kanto/eidos/tables/overworld.txt"
    inputs += [table, *HERE.glob("*.tsv"), *HERE.glob("patches/*"), *HERE.glob("streets/*"),
              ROOT / "maps/badges.py", HERE / "requirements.txt", HERE.parent / "casino/import_hg.py",
              HERE.parent / "music/import_hgss.py", *HERE.parent.glob("models/hgss/cycling/*.py"),
              ROOT / "kenon/core/src/bin/kenon-map/hgss/room/extract.py",
              ROOT / "mods/kanto/wb_sound_data.sdat/sdat.txt"]
    if DATA.exists():
        # Distinguish standalone HGSS extraction.
        inputs += [HERE / "packs.sha256", ROOT / "updates/generators/recipes.json"]
        inputs += [ROOT / "updates/generators/snorlax.c", ROOT / "updates/generators/input.h", DATA / "a/0/4/9"]
    generated = CACHE / ("kanto-" + digest(inputs + [raw / "source.sha256"]))

    def reconstruct(stage):
        exe = python()
        subprocess.run([exe, HERE / "rebuild.py", raw, "--output", stage], check=True)
        if DATA.exists():
            from packs import compile_maps, generated_outputs
            run_generator("snorlax", stage / "generated" / black2.RECIPES["snorlax"]["output"],
                          {"black/data/": DATA, "raw/": raw})
            kenon = ROOT / "kenon"
            subprocess.run(["cargo", "build", "--quiet", "--locked", "--release", "--target-dir",
                            kenon / "target", "-p", "kenon-core", "--bin", "kenon-map"], cwd=kenon, check=True)
            compile_maps(stage, stage / "mods/kanto", kenon / "target/release/kenon-map", DATA,
                         generated=generated_outputs())
        subprocess.run([exe, HERE / "sprite_library.py", raw, table,
                        stage / "mods/kanto/hgss/overworld"], check=True)
        subprocess.run([exe, HERE / "library.py", raw,
                        stage / "assets/models/hgss/heartgold-jp.zip"], check=True)

    build(generated, reconstruct)
    link(generated, LOCAL / "heartgold/kanto")
    install(generated, overrides)
    for name, job in black2.RECIPES.items():
        if job["module"] == "portrait":
            run_generator(name, ROOT / "mods/kanto" / job["output"], {"raw/": raw, "base/": ROOT / "mods/kanto"})
    return raw


def install(generated, overrides):
    # Copy only declared outputs. No hard links between editable worktrees.
    state = LOCAL / "installed.json"
    old = json.loads(state.read_text()) if state.is_file() else {}
    legacy = {}
    for line in (HERE / "legacy.sha256").read_text().splitlines():
        checksum, name = line.split("  ", 1)
        legacy[name] = checksum
    new = {}
    preserved = []
    names = json.loads((generated / ".complete.json").read_text())
    # Local play shows the generators' outputs over the imported packs.
    overlay = {"mods/kanto/" + n.removeprefix("generated/"): n for n in names if n.startswith("generated/")}
    for name in sorted({n for n in names if not n.startswith("generated/")} | set(overlay) | set(overrides)):
        if name in {"mods/kanto/wb_sound_data.sdat/sdat.txt", "assets/music/hgss.csv"}:
            continue
        source = overrides.get(name, generated)
        src, dest = source / overlay.get(name, name), ROOT / name
        if not dest.resolve().is_relative_to(ROOT) or dest.is_symlink():
            raise ValueError(f"Chemin de sortie non valide : {dest}")
        previous = old.get(name)
        if isinstance(previous, dict) and previous["version"] == source.name and dest.is_file():
            if dest.stat().st_mtime_ns == previous["mtime"] and dest.stat().st_size == previous["size"]:
                new[name] = previous
                continue
        expected = hashlib.sha256(src.read_bytes()).hexdigest()
        current = hashlib.sha256(dest.read_bytes()).hexdigest() if dest.is_file() else None
        if current != expected:
            installed = previous.get("sha256") if isinstance(previous, dict) else None
            if current and current not in (installed, legacy.get(name)):
                preserved.append(name)
                continue
            dest.parent.mkdir(parents=True, exist_ok=True)
            with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
                copy = Path(tmp) / "asset"
                shutil.copyfile(src, copy)
                copy.replace(dest)
        new[name] = dict(version=source.name, sha256=expected,
                         mtime=dest.stat().st_mtime_ns, size=dest.stat().st_size)
    # Earlier recipes replaced trainers of Black. These copies would stay active.
    for line in (HERE / "obsolete.sha256").read_text().splitlines():
        checksum, name = line.split("  ", 1)
        dest = ROOT / "mods/kanto" / name
        if dest.is_file() and not dest.is_symlink() and hashlib.sha256(dest.read_bytes()).hexdigest() == checksum:
            dest.unlink()
    if preserved:
        report = LOCAL / "preserved.txt"
        if not report.exists() or report.read_text().splitlines() != preserved:
            report.write_text("\n".join(preserved) + "\n")
            print(f"{len(preserved)} variantes locales conservées. Voir {report}", file=sys.stderr)
    else:
        (LOCAL / "preserved.txt").unlink(missing_ok=True)
    if new != old:
        with tempfile.TemporaryDirectory(dir=LOCAL) as tmp:
            saved = Path(tmp) / "installed"
            saved.write_text(json.dumps(new))
            saved.replace(state)


def catalog(raw, query):
    if not DATA.is_dir():
        raise ValueError("Extraction Noir absente. Lancez Eidos ou définissez DATA.")
    sources = [HERE / "catalog.py", HERE / "catalog.html", HERE / "portraits.py",
               ROOT / "kenon/core/src/maprender.rs", ROOT / "kenon/core/src/bin/kenon-map/assets.rs",
               ROOT / "assets/sprites/bw.csv", HERE / "sprites.tsv", HERE / "portraits.tsv"]
    version = digest(sources)
    for game, data in [("heartgold", raw), ("black", DATA)]:
        key = version
        if game == "black":
            key += "-" + digest([data / s for s in ("a/0/4/9", "a/0/7/2", "a/0/2/5", "a/0/1/4")])
        dest = CACHE / f"{game}-catalog-{key}"
        build(dest, lambda stage: subprocess.run(
            [python(), HERE / "catalog.py", game, data, stage], check=True, stdout=sys.stderr))
        link(dest, LOCAL / game / "catalog")
        root = LOCAL / game / "catalog"
        if not query:
            print(root / "index.html")
            continue
        terms = query.lower().split()
        for row in json.loads((root / "index.json").read_text()):
            text = json.dumps(row, ensure_ascii=False).lower()
            if all(word in text for word in terms):
                print(json.dumps(dict(game=game, **row,
                                      preview=str(root / row["image"]) if "image" in row else None),
                                 ensure_ascii=False))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["prepare", "catalog", "followers"])
    parser.add_argument("--rom", type=Path)
    parser.add_argument("--black2", type=Path, help="import all NitroFS files from Black 2 or White 2 (.nds or .zip)")
    parser.add_argument("--find", help="search both catalogs, one JSON record per result")
    args = parser.parse_args()
    CACHE.mkdir(parents=True, exist_ok=True, mode=0o700)
    with (CACHE / "setup.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if args.command == "followers":
            followers()
            return
        raw = prepare(args.rom, args.black2)
        if args.command == "catalog" or args.find:
            catalog(raw, args.find)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        sys.exit(f"game-assets: {error}")
