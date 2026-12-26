"""One Eidos module per local build, shared by every requested host."""

import hashlib
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
EIDOS = ROOT / "eidos"


def imported_files():
    return {
        "mods/kanto/" + line.split("  ", 1)[1]
        for manifest in (
            EIDOS / "launcher/src-tauri/src/heartgold.sha256",
            ROOT / "scenario/heartgold/packs.sha256",
        )
        for line in manifest.read_text().splitlines()
    }


def build_directory(home):
    # CMake caches absolute source paths. Reuse this checkout's cache only.
    out = home / "build"
    cache = out / "eidos/module/CMakeCache.txt"
    if cache.exists() and f"CMAKE_HOME_DIRECTORY:INTERNAL={EIDOS}" not in cache.read_text().splitlines():
        return out / hashlib.sha256(os.fsencode(ROOT)).hexdigest()[:16]
    return out


def clients(platforms, channel, out):
    if not platforms:
        return
    if sys.platform != "darwin" and set(platforms) & {"macos", "ios"}:
        raise ValueError("Apple builds require macOS and Xcode.")
    common = ["--kanto-channel", str(channel)]
    base = out / "eidos"
    args = [
        sys.executable,
        EIDOS / "tools/build64.py",
        "--fetch",
        "--fast",
        "--build-dir",
        base,
        "--aletheia-root",
        ROOT / "aletheia",
        *common,
    ]
    if "macos" not in platforms:
        args.append("--module-only")
    env = dict(os.environ, CARGO_TARGET_DIR=str(out / "cargo"), KANTO_BUNDLE=str(out / "onboarding.zip"))
    subprocess.run(args, cwd=ROOT, env=env, check=True)
    for platform in ("android", "ios"):
        if platform not in platforms:
            continue
        args = [
            sys.executable,
            EIDOS / platform / "build.py",
            "--module",
            base / "module/eidos_boot.wasm",
            "--build-dir",
            out / platform,
            *common,
        ]
        if platform == "ios":
            args.append("--device")
        subprocess.run(args, cwd=ROOT, env=env, check=True)


def resources(mods):
    # ROM outputs can sit next to the mod's own files. Never package either import manifest's outputs.
    generated = imported_files()
    if "kanto" in mods:
        sound = "mods/kanto/wb_sound_data.sdat/"
        index = (ROOT / sound / "sdat.txt").read_text()
        names = re.findall(r"= ([a-zA-Z0-9_/-]+\.(?:sbnk|sseq|swar))", index)
        for file in sorted({"sdat.txt", *names}):
            path = ROOT / sound / file
            if sound + file not in generated:
                if path.resolve() != path or not path.is_file():
                    raise ValueError(f"Missing mod sound resource - {file}")
                yield path, sound + file
    files = subprocess.check_output(
        [
            "git",
            "ls-files",
            "-z",
            "--",
            "mods/kanto/a",
            "mods/kanto/*.rgba",
            "mods/kanto/kanto.badgecase",
            "mods/kanto/kanto.badges",
            "mods/kanto/kanto.dex",
            "mods/*/profile-defaults.ini",
        ],
        cwd=ROOT,
        text=True,
    )
    for name in files.strip("\0").split("\0"):
        path = ROOT / name
        if not name or path.resolve() != path or path.suffix.lower() in {".nds", ".sav", ".key", ".exe"}:
            raise ValueError(f"Unexpected game resource - {name}")
        if name.split("/")[1] in mods and name not in generated:
            yield path, name


def theme(home):
    builtin = Path(__file__).with_name("ui")
    private = home / "ui"
    for name in ("buttons.png", "setup.png", "home.png"):
        folder = private if name != "buttons.png" and (private / name).is_file() else builtin
        yield folder / name, "tools/ui/" + name


def bundle(channel, out, public, release):
    """Embed a signed offline baseline and a source-dependent IPKJ patch."""
    import tempfile
    import zipfile

    here = Path(__file__).resolve().parent
    sys.path.insert(0, str(ROOT / "scenario/heartgold"))
    import cache as assets
    out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        recipe = Path(tmp) / "recipe.zip"
        subprocess.run([assets.python(), here / "rom_patch.py", recipe], check=True)
        target = Path(tmp) / "onboarding.zip"
        with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
            z.write(recipe, "recipe.zip", zipfile.ZIP_STORED)
            z.write(public / "manifest.json", "manifest.json")
            for name in release["mods"]:
                digest = release["packages"][name]["sha256"]
                z.write(public / (digest + ".zip"), digest + ".zip", zipfile.ZIP_STORED)
            for path, name in resources(release["mods"]):
                z.write(path, name)
            for path, name in theme(channel.parent):
                z.write(path, name)
        target.replace(out / "onboarding.zip")
