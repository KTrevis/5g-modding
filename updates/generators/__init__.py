"""Package programs and original artwork only. No ROM or converted cache access."""
import hashlib
import io
import json
import os
from pathlib import Path
import runpy
import subprocess
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PREFIX = "mods/kanto/generators/"
CRATES = HERE
RUST_TARGET = "wasm32-unknown-unknown"
BADGES = "Boulder Cascade Thunder Rainbow Soul Marsh Volcano Earth".split()


def compile_module(source, target):
    sdk = os.getenv("WASI_SDK_PREFIX")
    if not sdk:
        tools = runpy.run_path(str(ROOT / "eidos/tools/fetch_wasm.py"))
        sdk = tools["locate"](tools["cache_dir"](None), tools["host_key"]()).get("WASI_SDK_PREFIX")
    if not sdk:
        raise ValueError("Install the WASI SDK with python3 eidos/tools/fetch_wasm.py")
    subprocess.run([Path(sdk) / "bin/clang", "-O2", "-Wall", "-Werror",
                    "-mexec-model=reactor", "-Wl,--export=generate,--export=__heap_base,--strip-all",
                    source, "-o", target], check=True)
    return target.read_bytes()


def compile_crate(name):
    """Build a Rust generator. It shares its code with Kenon."""
    host = subprocess.check_output(["rustc", "--print", "target-libdir", "--target", RUST_TARGET], text=True)
    if not Path(host.strip()).is_dir():
        raise ValueError(f"Install the Rust target with rustup target add {RUST_TARGET}")
    target = ROOT / "kenon/target"
    cargo = Path(os.getenv("CARGO_HOME", Path.home() / ".cargo"))
    flags = ["-Clink-arg=--export=__heap_base", f"--remap-path-prefix={cargo}=cargo", f"--remap-path-prefix={ROOT}=."]
    env = dict(os.environ, CARGO_ENCODED_RUSTFLAGS="\x1f".join(flags))
    subprocess.run(["cargo", "build", "--quiet", "--locked", "--release", "--target", RUST_TARGET,
                    "--target-dir", target], cwd=CRATES / name, env=env, check=True)
    return (target / RUST_TARGET / "release" / (name + ".wasm")).read_bytes()


def package_files(required=()):
    files = {}
    files["outputs.json"] = (HERE / "outputs.json").read_bytes()
    files["groups.json"] = (HERE / "groups.json").read_bytes()
    groups = json.loads(files["groups.json"])
    jobs = json.loads((HERE / "recipes.json").read_bytes())
    ids = {rom["id"] for rom in required}
    for job in jobs.values():
        for path in job.get("inputs", []):
            if path.startswith("rom/"):
                parts = path.split("/")
                if (len(parts) != 3 or parts[1] not in ids or not parts[2].isascii()
                        or not parts[2].isdecimal() or int(parts[2]) >= 65536):
                    raise ValueError(f"Unknown required ROM or NitroFS file - {path}")
    for ext in ("png", "glb"):
        names = [name + "." + ext for name in BADGES]
        for name in names:
            files[name] = (ROOT / "maps/badges/kanto" / name).read_bytes()
        jobs["badgecase" if ext == "png" else "badges"]["inputs"] = ["art/" + n for n in names]
    with tempfile.TemporaryDirectory() as tmp:
        for name in sorted(set(groups.values()) | {job["module"] for job in jobs.values()}):
            if (CRATES / name / "Cargo.toml").is_file():
                files[name + ".wasm"] = compile_crate(name)
                continue
            files[name + ".wasm"] = compile_module(HERE / (name + ".c"), Path(tmp) / (name + ".wasm"))
    files["recipes.json"] = json.dumps(list(jobs.values()), separators=(",", ":")).encode()
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as archive:
        for name, data in sorted(files.items()):
            archive.writestr(zipfile.ZipInfo(name), data)
    data = buf.getvalue()
    return {PREFIX + hashlib.sha256(data).hexdigest(): data}
