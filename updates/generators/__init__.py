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
            files[name + ".wasm"] = compile_module(HERE / (name + ".c"), Path(tmp) / (name + ".wasm"))
    files["recipes.json"] = json.dumps(list(jobs.values()), separators=(",", ":")).encode()
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as archive:
        for name, data in sorted(files.items()):
            archive.writestr(zipfile.ZipInfo(name), data)
    data = buf.getvalue()
    return {PREFIX + hashlib.sha256(data).hexdigest(): data}
