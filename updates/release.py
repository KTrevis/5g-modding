"""Build repeatable component packages from the current engine and mod sources."""

import hashlib
import io
import json
import os
import re
import runpy
import subprocess
import sys
import tempfile
import time
import zipfile
from pathlib import Path

from client import STATE, encode, verify
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from native import imported_files, maps

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
DEFAULT_MODS = (HERE / "mods.txt").read_text().split()


def signing_key(home):
    path = home / "signing.key"
    if not path.exists():
        key = Ed25519PrivateKey.generate()
        with os.fdopen(os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600), "wb") as stream:
            stream.write(key.private_bytes_raw())
    return Ed25519PrivateKey.from_private_bytes(path.read_bytes())


def package(public, files):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as archive:
        for path, data in sorted(files.items()):
            archive.writestr(zipfile.ZipInfo(path), data, zipfile.ZIP_DEFLATED)
    blob = buf.getvalue()
    digest = hashlib.sha256(blob).hexdigest()
    dest = public / (digest + ".zip")
    if not dest.exists() or dest.read_bytes() != blob:
        tmp = dest.with_suffix(".tmp")
        tmp.write_bytes(blob)
        tmp.replace(dest)
    return {"sha256": digest, "size": len(blob), "files": sorted(files)}


def mod_catalog(root=ROOT):
    paths = sorted((root / "mods").glob("*/eidos_mod.json"))
    catalog = {p.parent.name: json.loads(p.read_bytes()) for p in paths}
    # Keep the existing Kanto load order, then list other mods alphabetically.
    return {name: catalog[name] for name in dict.fromkeys([*DEFAULT_MODS, *catalog]) if name in catalog}


def validate_mods(mods, catalog):
    if not mods:
        return "Select at least one mod."
    if len(set(mods)) != len(mods):
        return "Duplicate mod selection."
    for name in mods:
        if name not in catalog:
            return f"Unknown mod - {name}"
        missing = sorted(set(catalog[name].get("dependencies", [])) - set(mods))
        if missing:
            return f"{name} requires " + ", ".join(missing)
    return True


def sources(folder):
    # Positive list. Never walk extracted archives, sound banks or local profiles.
    files = [folder / "eidos_mod.json"]
    files.extend(
        p
        for p in folder.rglob("*.lua")
        if not {"test", "tests", "types"}.intersection(p.relative_to(folder).parts)
    )
    files.extend(folder.glob("*.txt"))
    files.extend((folder / "eidos/tables").glob("*.txt"))
    result = {}
    imported = imported_files() if folder.name == "kanto" else set()
    for p in files:
        name = f"mods/{folder.name}/{p.relative_to(folder).as_posix()}"
        if name in imported:
            continue
        if p.resolve() != p or not p.is_file():
            raise ValueError(f"Missing file or unsupported symlink - {p}")
        content = p.read_bytes()
        content.decode("utf-8")
        if b"\0" in content:
            raise ValueError(f"Unexpected binary file - {p}")
        result[name] = content
    code = json.loads(result[f"mods/{folder.name}/eidos_mod.json"]).get("code")
    if code is not None:
        module = folder / "mod.wasm"
        if code != module.name or module.resolve() != module or not module.is_file():
            raise ValueError(f"Expected a compiled mod.wasm - {folder.name}")
        binary = module.read_bytes()
        if not binary.startswith(b"\0asm\x01\0\0\0"):
            raise ValueError(f"Invalid WebAssembly module - {folder.name}")
        result[f"mods/{folder.name}/mod.wasm"] = binary
    return result


def build(host, public, key, mods=DEFAULT_MODS, root=ROOT, relay_port=4141):
    public.mkdir(parents=True, exist_ok=True)
    validation = validate_mods(mods, mod_catalog(root))
    if validation is not True:
        raise ValueError(validation)
    packages = {}
    if host:
        packages["engine"] = package(
            public,
            {"game.exe": (host / "eidos.exe").read_bytes(), "SDL3.dll": (host / "SDL3.dll").read_bytes()},
        )
        packages["launcher"] = package(
            public,
            {
                "tools/update.py": (HERE / "client.py").read_bytes(),
                "tools/prepare.py": (root / "scenario/heartgold/windows/prepare.py").read_bytes(),
            },
        )
    for name in mods:
        if not re.fullmatch("[a-z0-9][a-z0-9_-]*", name) or name in ("engine", "launcher"):
            raise ValueError(f"Invalid mod ID - {name}")
        files = sources(root / "mods" / name)
        meta = json.loads(files[f"mods/{name}/eidos_mod.json"])
        deps = meta.get("dependencies", [])
        if (
            meta["id"] != name
            or meta["api"] != 7
            or ("code" in meta and meta["code"] != "mod.wasm")
            or set(deps) - set(mods)
            or ("lua" in meta and f"mods/{name}/" + meta["lua"] not in files)
        ):
            raise ValueError(f"Incompatible mod or missing dependency - {name}")
        packages[name] = dict(package(public, files), version=meta["version"], dependencies=deps)
    revision_for = runpy.run_path(str(ROOT / "eidos/tools/report_build.py"))["revision"]
    revision = time.time_ns()
    seconds, nanos = divmod(revision, 1_000_000_000)
    version = time.strftime("%Y%m%d-%H%M%S", time.gmtime(seconds)) + f".{nanos:09d}Z"
    data = {
        "format": 2,
        "platform": "all",
        "api": 7,
        "version": version,
        "revision": revision,
        "mods_git": revision_for("mods") if root == ROOT else "unknown",
        "relay_port": relay_port,
        "mods": mods,
        "packages": packages,
    }
    files = {name: path.read_bytes() for path, name in maps(mods)}
    if files:
        # The client rejects the whole release for one bad path.
        taken = {path.lower() for pkg in packages.values() for path in pkg["files"]}
        part = r"[a-zA-Z0-9_-]+(\.[a-zA-Z0-9_-]+)*"
        for name in files:
            if name.lower() in taken or not re.fullmatch(f"{part}(/{part})*", name):
                raise ValueError(f"Invalid map file name - {name}")
            taken.add(name.lower())
        # Outside "packages", so clients that predate map updates ignore it.
        data["maps"] = package(public, files)
    write_manifest(public, key, data)
    return data


def write_manifest(public, key, data):
    # Existing Windows clients read the outer v1 envelope. Other targets use
    # only the signed common view, which never contains native packages.
    def signed(payload):
        return {"release": payload, "signature": key.sign(encode(payload)).hex()}

    shared = {**data, "packages": {name: data["packages"][name] for name in data["mods"]}}
    envelope = signed(shared)
    if "engine" in data["packages"]:
        windows = {**data, "format": 1, "platform": "windows-x64"}
        envelope = {**signed(windows), "shared": envelope}
    raw = encode(envelope)
    verify(raw, key.public_key(), "all")
    verify(raw, key.public_key(), "windows-x64")
    draft = public / ".manifest"
    draft.write_bytes(raw)
    draft.replace(public / "manifest.json")


def windows_tools(cache):
    from windows import zig

    compiler = zig(cache)
    core = cache / "libkanto_updater.a"
    subprocess.run(
        [sys.executable, HERE / "core/build.py", "x86_64-pc-windows-gnu", core, "--zig", compiler],
        check=True,
    )
    bootstrap = cache / "bootstrap.exe"
    subprocess.run(
        [
            compiler,
            "cc",
            "-target",
            "x86_64-windows-gnu",
            "-Os",
            "-municode",
            "-Wl,--subsystem,windows",
            HERE / "bootstrap.c",
            core,
            "-lws2_32",
            "-lbcrypt",
            "-lntdll",
            "-luserenv",
            "-ladvapi32",
            "-lunwind",
            "-o",
            bootstrap,
        ],
        check=True,
    )
    return bootstrap


def client_zip(host, dest, public, key, url, cache):
    bootstrap = windows_tools(cache)
    raw = (public / "manifest.json").read_bytes()
    release = verify(raw, key.public_key())
    config = {"url": url.rstrip("/"), "key": key.public_key().public_bytes_raw().hex()}
    from windows import write_runtime

    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as stage:
        tmp = Path(stage) / "client.zip"
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as out:
            write_runtime(out, host, cache, release["mods"])
            # Keep the signed package paths compatible with legacy bootstraps.
            for component, pkg in release["packages"].items():
                prefix = "Kanto/tools/" if component == "engine" else "Kanto/"
                with zipfile.ZipFile(public / (pkg["sha256"] + ".zip")) as archive:
                    for path in pkg["files"]:
                        out.writestr(prefix + path, archive.read(path))
            out.write(bootstrap, "Kanto/eidos.exe")
            out.writestr("Kanto/tools/channel.json", encode(config))
            out.writestr("Kanto/" + STATE, raw)
        tmp.replace(dest)
