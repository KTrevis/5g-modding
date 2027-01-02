"""Cross-build the Windows host, ROM importers and portable runtime."""

import os
import shlex
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

from client_config import verify_client
from native import EIDOS, ROOT, import_recipes, installer_resources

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


def build_import(host, compiler, env):
    """Keep the Windows conversion data inside the remotely replaceable DLL."""
    with tempfile.TemporaryDirectory(dir=host) as tmp:
        bundle = Path(tmp) / "import.zip"
        with zipfile.ZipFile(bundle, "w") as archive:
            import_recipes(archive, tmp)
            archive.write(EIDOS / "launcher/src-tauri/src/heartgold.sha256", "tools/heartgold.sha256")
            archive.write(ROOT / "assets/heartgold/packs.sha256", "tools/scenario/heartgold/packs.sha256")
        subprocess.run([sys.executable, ROOT / "updates/core/build.py", TARGET, host / "libkanto_import.a",
                        "--zig", compiler, "--bundle", bundle], env=env, check=True)


def engine(cache, build):
    compiler = zig(cache)
    host = build / "windows"
    host.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, ZIG_LOCAL_CACHE_DIR=str(host / "zig-cache"))
    build_import(host, compiler, env)
    target = ["-target", "x86_64-windows-gnu"]
    cc = wrapper(host / "cc", compiler, "cc", *target)
    cxx = wrapper(host / "c++", compiler, "c++", *target)
    ar = wrapper(host / "ar", compiler, "ar")
    ranlib = wrapper(host / "ranlib", compiler, "ranlib")
    tools = subprocess.check_output([sys.executable, EIDOS / "tools/fetch_wasm.py", "--stage", "host"], text=True)
    paths = dict(line.split("=", 1) for line in tools.splitlines() if "=" in line)
    subprocess.run([sys.executable, EIDOS / "tools/fetch_sdl.py", "--flavor", "mingw"], check=True)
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
            "-DCMAKE_C_FLAGS=-O1 -g",
            "-DCMAKE_CXX_FLAGS=-O1 -g",
            "-DCMAKE_EXE_LINKER_FLAGS=",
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
    verify_client((host / "eidos.exe").read_bytes(), "windows-game")
    return host


def write_runtime(out, host, release):
    for path, name in installer_resources(release):
        out.write(path, "K5/." + name)
    out.write(EIDOS / "LICENSE", "K5/licenses/Eidos")
    for notice in ("LICENSE-MIT", "LEGAL.md", "GAMESPY-LICENSE.txt"):
        out.write(EIDOS / notice, f"K5/licenses/{notice}")
    out.write(ROOT / "kenon/LICENSE", "K5/licenses/Kenon")
    if isinstance(host, zipfile.ZipFile):
        # The previous release supplies only the third-party notices, never game data.
        for name in ("K5/licenses/Yoga", "K5/licenses/Lua.html", "K5/licenses/SDL3.txt"):
            out.writestr(name, host.read(name))
        return
    out.write(host / "_deps/yoga-src/LICENSE", "K5/licenses/Yoga")
    out.write(host / "_deps/lua54-src/doc/readme.html", "K5/licenses/Lua.html")
    sdl = next(
        line.split("=", 1)[1]
        for line in (host / "CMakeCache.txt").read_text().splitlines()
        if line.startswith("SDL3_PREFIX:")
    )
    out.write(Path(sdl).parent / "LICENSE.txt", "K5/licenses/SDL3.txt")
