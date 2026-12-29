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

from client_config import deploy_home, glitchtip_dsn, verify_client
from manifest import STATE, encode, validate_reports, verify
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
import changelog
import generators
import roms
from native import imported_files, maps, theme
import model_patches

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


def follower_assets(folder, table):
    """Ship only the sprite sheets declared by Followers, never the source archive."""
    for line in table.decode().splitlines():
        line = line.partition("#")[0].strip()
        if not line:
            continue
        if re.fullmatch(r"0x[0-9A-Fa-f]+ = kanto\.followers like 180 follower [0-9]+ (normal|shiny)", line):
            continue  # Generated on the player's device from HeartGold.
        match = re.fullmatch(r"0x[0-9A-Fa-f]+\s*=\s*(sprites/[0-9]{4}-(?:normal|shiny)\.png)\s+like\s+.*", line)
        if not match:
            raise ValueError(f"Invalid follower sprite declaration - {line}")
        name = match[1]
        path = folder / name
        if path.resolve() != path or not path.is_file():
            raise ValueError(f"Missing follower sprite or unsupported symlink - {path}")
        content = path.read_bytes()
        if not content.startswith(b"\x89PNG\r\n\x1a\n"):
            raise ValueError(f"Invalid follower PNG - {path}")
        yield f"mods/followers/{name}", content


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
    if folder.name == "followers":
        files.append(folder / "credits.tsv")
        for license_id in ("CC_BY-NC_4", "PMDCollab_1", "PMDCollab_2"):
            files.append(folder / f"license_history/LICENSE.{license_id}.md")
    result = {}
    imported = imported_files() if folder.name == "kanto" else set()
    for p in files:
        name = f"mods/{folder.name}/{p.relative_to(folder).as_posix()}"
        if name == "mods/kanto/diploma_art.lua":
            # A pre-v3 Windows bootstrap can run this mod once during migration.
            result[name] = b"return {}\n"
            continue
        if name in imported:
            continue
        if p.resolve() != p or not p.is_file():
            raise ValueError(f"Missing file or unsupported symlink - {p}")
        content = p.read_bytes()
        content.decode("utf-8")
        if b"\0" in content:
            raise ValueError(f"Unexpected binary file - {p}")
        result[name] = content
    if folder.name == "followers":
        result.update(follower_assets(folder, result["mods/followers/eidos/tables/overworld.txt"]))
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
    engine = json.loads((HERE / "engine.json").read_bytes())
    if not 1 <= engine["minimum"] <= engine["current"] <= 0xffffffff:
        raise ValueError("Invalid engine compatibility range")
    packages = {}
    if host:
        packages["engine"] = package(
            public,
            {"game.exe": (host / "eidos.exe").read_bytes(), "SDL3.dll": (host / "SDL3.dll").read_bytes()},
        )
        packages["engine"]["engine_version"] = engine["current"]
    for name in mods:
        if not re.fullmatch("[a-z0-9][a-z0-9_-]*", name) or name == "engine":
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
        "format": 3,
        "min_engine": max(engine["minimum"], 6 if "kanto" in mods else 2 if "followers" in mods else 1),
        "platform": "all",
        "api": 7,
        "version": version,
        "revision": revision,
        "mods_git": revision_for("mods") if root == ROOT else "unknown",
        "changelog": changelog.read(),
        "reports": validate_reports(json.loads((HERE / "reports.json").read_bytes())),
        "relay_port": relay_port,
        "mods": mods,
        "packages": packages,
    }
    required = roms.validate(json.loads(roms.CONFIG.read_bytes()))
    if required:
        if engine["current"] < 4:
            raise ValueError("Additional ROMs require engine 4")
        data["roms"] = required
        data["min_engine"] = max(4, data["min_engine"])
    if host:
        ui = {name: path.read_bytes() for path, name in theme(public.parent)}
        for name in ("launcher.dll", "SDL3.dll"):
            ui["tools/ui/" + name] = (host / name).read_bytes()
        data["windows_ui"] = package(public, ui)
    files = {name: path.read_bytes() for path, name in maps(mods)}
    if "kanto" in mods:
        files.update(model_patches.package_files(root))
        files.update(generators.package_files(required))
    if files:
        # The client rejects the whole release for one bad path.
        taken = {path.lower() for pkg in packages.values() for path in pkg["files"]}
        part = r"[a-zA-Z0-9_-]+(\.[a-zA-Z0-9_-]+)*"
        for name in files:
            if name.lower() in taken or not re.fullmatch(f"{part}(/{part})*", name):
                raise ValueError(f"Invalid map file name - {name}")
            taken.add(name.lower())
        # One archive for all maps and their asset patches.
        data["maps"] = package(public, files)
    write_manifest(public, key, data)
    return data


def android_package(public, version, debug):
    """Check the artifact itself, including its cryptographic signature."""
    android = runpy.run_path(str(ROOT / "eidos/android/build.py"))
    tools = Path(android["android_sdk"]()) / "build-tools"
    versions = [d for d in tools.iterdir() if re.fullmatch(r"[0-9]+[.][0-9]+[.][0-9]+", d.name)
                and (d / "aapt").is_file() and (d / "apksigner").is_file()]
    if not versions:
        raise ValueError("Install Android SDK build-tools")
    sdk = max(versions, key=lambda d: tuple(map(int, d.name.split("."))))
    kind = "debug" if debug else "release"
    apk = ROOT / f"eidos/android/app/build/outputs/apk/{kind}/app-{kind}.apk"
    if not apk.is_file() or apk.stat().st_size > 128 << 20:
        raise ValueError("Missing or oversize signed Android APK")
    identity = subprocess.check_output([sdk / "aapt", "dump", "badging", apk], text=True)
    if (not identity.startswith(f"package: name='org.projectholon.k5' versionCode='{version}' ")
            or "application-label:'K5'" not in identity.splitlines()
            or "android.permission.REQUEST_INSTALL_PACKAGES" not in identity
            or ("application-debuggable" in identity) != debug):
        raise ValueError("Wrong Android package, version, build type or missing updater")
    signature = subprocess.check_output(
        [sdk / "apksigner", "verify", "--print-certs", apk], text=True,
        env=dict(os.environ, JAVA_HOME=android["java_home"]()))
    certs = re.findall(r"^Signer #[0-9]+ certificate SHA-256 digest: ([0-9a-f]{64})$", signature, re.M)
    if len(certs) != 1:
        raise ValueError("Expected one APK signer")
    with zipfile.ZipFile(apk) as archive:
        binary = archive.read("lib/arm64-v8a/libmain.so")
        verify_client(binary, "android", glitchtip_dsn(deploy_home()))
        if b"offerKantoUpdate" not in binary or not any(
            b"offerKantoUpdate" in archive.read(name) for name in archive.namelist() if name.endswith(".dex")
        ):
            raise ValueError("Missing Android installer bridge")
    result = {"version": version, "certificate": certs[0]}
    if public is not None:
        result.update(package(public, {"Kanto.apk": apk.read_bytes()}))
    return result


def windows_packages(public, cache, mods):
    from native import resources
    exe = windows_tools(cache).read_bytes()
    if not exe.startswith(b"MZ"):
        raise ValueError("Invalid Windows bootstrap")
    result = {"windows_bootstrap": package(public, {"eidos.exe": exe})}
    extra = {name: path.read_bytes() for path, name in resources(mods)
             if name.startswith("mods/kanto/wb_sound_data.sdat/") or name.endswith("/profile-defaults.ini")}
    if extra:
        result["windows_assets"] = package(public, extra)
    return result


def desktop_package(public, platform, path, revision):
    """Sign the exact application built with this offline baseline."""
    if platform == "macos":
        subprocess.run(["codesign", "--verify", "--deep", "--strict", path], check=True)
        executable = path / "Contents/MacOS/eidos"
        arch = subprocess.check_output(["lipo", "-archs", executable], text=True).strip()
        if arch not in ("arm64", "x86_64"):
            raise ValueError(f"Unknown Mac architecture: {arch}")
        target = "macos-" + arch
        files = {}
        for file in sorted((path / "Contents").rglob("*")):
            if file.is_symlink():
                raise ValueError(f"Unexpected symlink in Mac app: {file}")
            if file.is_file():
                files["Eidos.app/" + file.relative_to(path).as_posix()] = file.read_bytes()
    elif platform == "linux":
        image = path.read_bytes()
        if image[:5] != b"\x7fELF\x02" or image[8:11] != b"AI\x02" or image[18:20] != b">\0":
            raise ValueError("Expected a Linux x86_64 AppImage")
        target = "linux-x86_64"
        files = {"Kanto.AppImage": image}
    else:
        raise ValueError(f"Unsupported desktop target: {platform}")
    if sum(map(len, files.values())) > 128 << 20:
        raise ValueError(f"Oversize application: {path}")
    return target, dict(package(public, files), revision=revision)


def windows_transition(previous, key, data):
    """Keep the last two-cartridge content usable by pre-6 Windows updaters."""
    if not previous:
        return None
    old = verify(previous, key.public_key(), previous=True, legacy=True)
    if "engine" not in old["packages"] or "kanto" not in old["mods"]:
        return None
    if "engine6" not in json.loads(previous) and (
            old.get("roms") or not any(r["id"] == "black2" for r in data.get("roms", []))):
        return None
    engine = data["packages"].get("engine", {})
    if engine.get("engine_version", 0) < 6 or not all(k in data for k in ("windows_ui", "windows_bootstrap")):
        raise ValueError("Rebuild the Windows launcher and bootstrap with engine 6")
    if data["revision"] - 1 <= old["revision"]:
        raise ValueError("No revision available for the Windows launcher update")
    # Old clients run their installed generator interpreter during install.
    # Preserve the last compatible maps, mods and asset package across releases.
    old["packages"]["engine"] = engine
    old.update(revision=data["revision"] - 1, min_engine=6)
    for field in ("windows_ui", "windows_bootstrap", "desktop", "android", "reports"):
        if field in data:
            old[field] = data[field]
    return old


def write_manifest(public, key, data, *, transition=None):
    def signed(value):
        return {"release": value, "signature": key.sign(encode(value)).hex()}

    envelope = signed(data)
    if transition is not None:
        envelope = dict(signed(transition), engine6=envelope)
    raw = encode(envelope)
    if len(raw) > 2 << 20:
        raise ValueError("Signed release exceeds the launcher limit")
    if transition is not None:
        verify(raw, key.public_key(), legacy=True)
    verify(raw, key.public_key())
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
    verify_client(bootstrap.read_bytes(), "windows", glitchtip_dsn(deploy_home()))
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
            for component, pkg in release["packages"].items():
                prefix = "Kanto/tools/" if component == "engine" else "Kanto/."
                with zipfile.ZipFile(public / (pkg["sha256"] + ".zip")) as archive:
                    for path in pkg["files"]:
                        out.writestr(prefix + path, archive.read(path))
            ui = release["windows_ui"]
            with zipfile.ZipFile(public / (ui["sha256"] + ".zip")) as archive:
                for path in ui["files"]:
                    out.writestr("Kanto/" + path, archive.read(path))
            # A fresh Windows ZIP already records this version as installed.
            if maps_pkg := release.get("maps"):
                patches = [n for n in maps_pkg["files"] if n.startswith((model_patches.PREFIX, generators.PREFIX))]
                if patches:
                    with zipfile.ZipFile(public / (maps_pkg["sha256"] + ".zip")) as archive:
                        for path in patches:
                            out.writestr("Kanto/." + path, archive.read(path))
            out.writestr("Kanto/tools/private-mods-v1", b"1")
            out.write(bootstrap, "Kanto/eidos.exe")
            out.writestr("Kanto/tools/channel.json", encode(config))
            out.writestr("Kanto/" + STATE, raw)
        tmp.replace(dest)
