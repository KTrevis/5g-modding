"""Cross-build the Windows host, ROM importers and portable runtime."""

import hashlib
import os
import shlex
import subprocess
import sys
import zipfile
from pathlib import Path
from urllib.request import urlopen

from native import EIDOS, ROOT, resources, theme

TARGET = "x86_64-pc-windows-gnu"


def zig(cache):
    folder = cache / "zig-0.14.1"
    compiler = folder / "ziglang/zig"
    if not compiler.exists():
        subprocess.run(
            [sys.executable, "-m", "pip", "install", "--quiet", "--target", folder, "ziglang==0.14.1"],
            check=True,
        )
    return compiler


def wrapper(path, *args):
    script = "#!/bin/sh\nexec " + shlex.join(list(map(str, args))) + ' "$@"\n'
    if not path.exists() or path.read_text() != script:
        path.write_text(script)
        path.chmod(0o755)
    return path


def engine(cache, build):
    compiler = zig(cache)
    host = build / "windows"
    host.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, ZIG_LOCAL_CACHE_DIR=str(host / "zig-cache"))
    # Rust's WinRT imports use dlltool to build the import libraries.
    dlltools = host / "dlltools"
    dlltools.mkdir(exist_ok=True)
    wrapper(dlltools / "x86_64-w64-mingw32-dlltool", compiler, "dlltool")
    env["PATH"] = str(dlltools.resolve()) + os.pathsep + env["PATH"]
    target = ["-target", "x86_64-windows-gnu"]
    cc = wrapper(host / "cc", compiler, "cc", *target)
    cxx = wrapper(host / "c++", compiler, "c++", *target)
    ar = wrapper(host / "ar", compiler, "ar")
    ranlib = wrapper(host / "ranlib", compiler, "ranlib")
    tools = subprocess.check_output([sys.executable, EIDOS / "tools/fetch_wasm.py", "--locate"], text=True)
    paths = dict(line.split("=", 1) for line in tools.splitlines() if "=" in line)
    sdl = subprocess.check_output(
        [sys.executable, EIDOS / "tools/fetch_sdl.py", "--locate", "mingw", "--arch", "x64"], text=True
    ).strip()
    subprocess.run(
        [
            "cmake",
            "-S",
            EIDOS / "host",
            "-B",
            host,
            "-G",
            "Ninja",
            "-DCMAKE_SYSTEM_NAME=Windows",
            "-DCMAKE_SYSTEM_PROCESSOR=x86_64",
            f"-DCMAKE_C_COMPILER={cc}",
            f"-DCMAKE_CXX_COMPILER={cxx}",
            f"-DCMAKE_AR={ar}",
            f"-DCMAKE_RANLIB={ranlib}",
            "-DCMAKE_C_FLAGS=-O1 -g0",
            "-DCMAKE_CXX_FLAGS=-O1 -g0",
            "-DCMAKE_EXE_LINKER_FLAGS=-s",
            f"-DEIDOS_ZIG={compiler}",
            "-DEIDOS_HOST_PARTS=96",
            "-DEIDOS_LUA_BRIDGE=ON",
            "-DEIDOS_HOST_WINDOWED=ON",
            "-DEIDOS_KANTO_PORTABLE=ON",
            f"-DSDL3_PREFIX={sdl}",
            f"-DEIDOS_WASM_MODULE={build / 'eidos/module/eidos_boot.wasm'}",
            *(f"-D{name}={paths[name]}" for name in ("WASM2C", "WABT_ROOT", "WASM_OPT")),
        ],
        check=True,
        env=env,
    )
    subprocess.run(["cmake", "--build", host, "--parallel", "3", "--target", "eidos"], check=True, env=env)
    return host


def importers(cache, host):
    compiler = zig(cache)
    install = EIDOS / "install"
    subprocess.run(
        [
            compiler,
            "cc",
            "-target",
            "x86_64-windows-gnu",
            "-Os",
            "-s",
            "-I",
            EIDOS / "sdk",
            "-I",
            install,
            *(install / f"{name}.c" for name in ("extract_main", "sha1", "blz", "ndsrom", "fsutil")),
            "-lshell32",
            "-o",
            host / "eidos_extract.exe",
        ],
        check=True,
    )
    # Zig supplies its own Windows CRT. Rust's GNU target explicitly requests MSVCRT.
    linker = host / "kenon-link"
    linker.write_text(
        """#!/bin/bash
args=()
for arg in "$@"; do
    case "$arg" in
        -l:libpthread.a|-lmsvcrt|-lgcc|-lgcc_eh|-lmingw32|-lmingwex) ;;
        *) args+=("$arg");;
    esac
done
exec """
        + shlex.quote(str(compiler))
        + ' cc -target x86_64-windows-gnu "${args[@]}" -lunwind -s\n'
    )
    linker.chmod(0o755)
    subprocess.run(
        [
            "cargo",
            "build",
            "--locked",
            "--release",
            "--target",
            TARGET,
            "--target-dir",
            cache / "cargo",
            "--manifest-path",
            ROOT / "kenon/Cargo.toml",
            "-p",
            "kenon-core",
            "--bin",
            "kenon-map",
        ],
        check=True,
        env=dict(os.environ, CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=str(linker)),
    )
    return cache / "cargo" / TARGET / "release/kenon-map.exe"


def python_archives(cache):
    name = "python-3.12.10-embed-amd64.zip"
    runtime = cache / name
    if not runtime.exists():
        with urlopen(f"https://www.python.org/ftp/python/3.12.10/{name}", timeout=60) as source:
            data = source.read()
    else:
        data = runtime.read_bytes()
    if (
        hashlib.sha256(data).hexdigest()
        != "4acbed6dd1c744b0376e3b1cf57ce906f9dc9e95e68824584c8099a63025a3c3"
    ):
        raise ValueError(f"Corrupt embedded Python archive - {runtime}")
    if not runtime.exists():
        runtime.write_bytes(data)
    yield runtime
    wheels = cache / "kanto-wheels"
    lock = Path(__file__).with_name("windows-requirements.txt")

    def verified():
        for line in lock.read_text().splitlines():
            spec, digest = line.split(" --hash=sha256:")
            pattern = spec.replace("==", "-") + "-*.whl"
            for path in wheels.glob(pattern):
                if hashlib.sha256(path.read_bytes()).hexdigest() == digest:
                    yield path
                    break
            else:
                return

    count = len(lock.read_text().splitlines())
    archives = list(verified())
    if len(archives) != count:
        subprocess.run(
            [
                sys.executable,
                "-m",
                "pip",
                "download",
                "--only-binary=:all:",
                "--no-deps",
                "--platform",
                "win_amd64",
                "--python-version",
                "312",
                "--implementation",
                "cp",
                "--abi",
                "cp312",
                "--dest",
                wheels,
                "--require-hashes",
                "-r",
                lock,
            ],
            check=True,
        )
        archives = list(verified())
        if len(archives) != count:
            raise ValueError("Invalid Windows Python dependencies.")
    yield from archives


def recipes():
    hg = ROOT / "scenario/heartgold"
    for file in (
        "player.py",
        "source.py",
        "rebuild.py",
        "portraits.py",
        "walking.py",
        "packs.py",
        "streets.py",
        "portraits.tsv",
        "models.tsv",
        "sprites.tsv",
        "packs.sha256",
    ):
        yield hg / file
    for pattern in ("patches/*.bsdiff", "streets/*.xor.z", "streets/recipes.json"):
        yield from sorted(hg.glob(pattern))
    yield from sorted((ROOT / "maps/plans").glob("*.json"))
    for file in (
        "maps/badges.py",
        "aletheia/tools/assets/lz11.py",
        "aletheia/tools/assets/narc.py",
        "scenario/casino/import_hg.py",
        "scenario/music/import_hgss.py",
        "scenario/models/hgss/cycling/bridge.py",
        "scenario/models/hgss/cycling/extract.py",
        "kenon/core/src/bin/kenon-map/hgss/room/extract.py",
    ):
        yield ROOT / file


def write_runtime(out, host, cache, mods):
    kenon = importers(cache, host)
    out.write(kenon, "Kanto/tools/kenon-map.exe")
    out.write(host / "eidos_extract.exe", "Kanto/tools/eidos_extract.exe")
    out.write(EIDOS / "launcher/src-tauri/src/heartgold.sha256", "Kanto/tools/heartgold.sha256")
    for path in recipes():
        out.write(path, "Kanto/tools/" + path.relative_to(ROOT).as_posix())
    for path, name in resources(mods):
        out.write(path, "Kanto/" + name)
    out.write(host / "launcher.dll", "Kanto/tools/ui/launcher.dll")
    out.write(host / "SDL3.dll", "Kanto/tools/ui/SDL3.dll")
    for path, name in theme(cache.parent):
        out.write(path, "Kanto/" + name)
    for archive in python_archives(cache):
        with zipfile.ZipFile(archive) as source:
            for entry in source.infolist():
                if entry.is_dir() or "tests" in entry.filename.split("/"):
                    continue
                out.writestr("Kanto/tools/python/" + entry.filename, source.read(entry))
    out.write(EIDOS / "LICENSE", "Kanto/licenses/Eidos")
    out.write(ROOT / "kenon/LICENSE", "Kanto/licenses/Kenon")
    out.write(host / "_deps/yoga-src/LICENSE", "Kanto/licenses/Yoga")
    out.write(host / "_deps/lua54-src/doc/readme.html", "Kanto/licenses/Lua.html")
    sdl = next(
        line.split("=", 1)[1]
        for line in (host / "CMakeCache.txt").read_text().splitlines()
        if line.startswith("SDL3_PREFIX:")
    )
    out.write(Path(sdl).parent / "LICENSE.txt", "Kanto/licenses/SDL3.txt")
