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

from client_config import deploy_home, glitchtip_dsn, verify_client, verify_linux_elf
from manifest import STATE, encode, validate_reports, verify
import changelog
import generators
import roms
from native import DEFAULT_MODS, LINUX_ARCH, imported_files, maps, mod_catalog, theme, validate_mods
import model_patches

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def signing_key(home):
    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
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


def follower_assets(folder, table):
    """Ship only the sprite sheets declared by Followers, never the source archive."""
    pack = json.loads((generators.HERE / "recipes.json").read_bytes())["followers"]["output"]
    for line in table.decode().splitlines():
        line = line.partition("#")[0].strip()
        if not line:
            continue
        if re.fullmatch(rf"0x[0-9A-Fa-f]+ = {re.escape(pack)} like 180 follower [0-9]+ (normal|shiny) hgss", line):
            continue  # Generated on the player's device from Black or White.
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


def stamp(data):
    revision = time.time_ns()
    seconds, nanos = divmod(revision, 1_000_000_000)
    version = time.strftime("%Y%m%d-%H%M%S", time.gmtime(seconds)) + f".{nanos:09d}Z"
    # The public tag identifies the release. Revision still orders updates and rebuilds.
    tag = os.environ.get("GITHUB_REF_NAME", "")
    if os.environ.get("GITHUB_REF_TYPE") == "tag" and re.fullmatch(r"v[0-9]+(?:\.[0-9]+){1,3}", tag):
        version = tag
    data.update(revision=revision, version=version)


def add_windows_engine(data, host, public, version):
    packages = data["packages"]
    packages["engine"] = package(
        public,
        {"game.exe": (host / "eidos.exe").read_bytes(), "SDL3.dll": (host / "SDL3.dll").read_bytes()},
    )
    packages["engine"]["engine_version"] = version
    ui = {name: path.read_bytes() for path, name in theme(public.parent)}
    for name in ("launcher.dll", "SDL3.dll"):
        ui["tools/ui/" + name] = (host / name).read_bytes()
    data["windows_ui"] = package(public, ui)


def add_navdex(files, root):
    """The installed updater accepts binary resources only in the Kanto maps archive."""
    for member in ("0/2/53.msg", "0/2/54.msg", "0/2/279.msg", "0/2/280.msg",
                   "2/4/676", "2/5/1011", "2/5/1012"):
        source = root / "mods/navdex/a/0" / member
        name = "mods/kanto/a/0/" + member
        if source.resolve() != source or not source.is_file():
            raise ValueError(f"Missing NavDex resource - {member}")
        data = source.read_bytes()
        if member.endswith(".msg"):
            # Merge only our new line. The other Kanto items share these banks.
            existing = files.get(name, b"")
            if re.search(rb"(?m)^\s*676\s*=", existing) or not re.fullmatch(rb"676 = [^\r\n]+\n?", data):
                raise ValueError(f"Conflicting NavDex text - {name}")
            data = existing + (b"\n" if existing and not existing.endswith(b"\n") else b"") + data
        elif name in files:
            raise ValueError(f"Conflicting NavDex resource - {name}")
        files[name] = data


def build(host, public, key, mods=DEFAULT_MODS, root=ROOT, relay_port=4141):
    public.mkdir(parents=True, exist_ok=True)
    validation = validate_mods(mods, mod_catalog(root))
    if validation is not True:
        raise ValueError(validation)
    engine = json.loads((HERE / "engine.json").read_bytes())
    if not 1 <= engine["minimum"] <= engine["current"] <= 0xffffffff:
        raise ValueError("Invalid engine compatibility range")
    packages = {}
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
    data = {
        "format": 3,
        "min_engine": max(engine["minimum"], 6 if "kanto" in mods else 2 if "followers" in mods else 1),
        "platform": "all",
        "api": 7,
        "mods_git": revision_for("mods") if root == ROOT else "unknown",
        "changelog": changelog.read(),
        "reports": validate_reports(json.loads((HERE / "reports.json").read_bytes())),
        "relay_port": relay_port,
        "mods": mods,
        "packages": packages,
    }
    stamp(data)
    required = roms.validate(json.loads(roms.CONFIG.read_bytes()))
    if required:
        if engine["current"] < 4:
            raise ValueError("Additional ROMs require engine 4")
        data["roms"] = required
        data["min_engine"] = max(4, data["min_engine"])
    if host:
        add_windows_engine(data, host, public, engine["current"])
    files = {name: path.read_bytes() for path, name in maps(mods)}
    if "kanto" in mods:
        files.update(model_patches.package_files(root))
        files.update(generators.package_files(required))
        if "navdex" in mods:
            add_navdex(files, root)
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


def android_package(public, version, debug, *, build_tools=None):
    """Check the artifact itself, including its cryptographic signature."""
    android = runpy.run_path(str(ROOT / "eidos/android/build.py"))
    tools = Path(android["android_sdk"]()) / "build-tools"
    versions = [d for d in tools.iterdir() if re.fullmatch(r"[0-9]+[.][0-9]+[.][0-9]+", d.name)
                and (d / "aapt").is_file() and (d / "apksigner").is_file()]
    if build_tools is not None:
        # apksigner output changes across SDK versions. Match the CI toolchain.
        versions = [d for d in versions if d.name == build_tools]
    if not versions:
        raise ValueError(f"Install Android SDK build-tools {build_tools or ''}".strip())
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
        raise ValueError(f"Expected one APK signer with build-tools {sdk.name}, found {len(certs)}")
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


def windows_packages(public, cache, mods, *, bootstrap=None):
    from native import resources
    exe = (bootstrap or windows_tools(cache)).read_bytes()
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
    elif platform in LINUX_ARCH:
        image = path.read_bytes()
        arch = LINUX_ARCH[platform]
        verify_linux_elf(image, arch, appimage=True)
        target = "linux-" + arch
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


def client_zip(host, dest, public, key, url, cache, *, bootstrap=None):
    bootstrap = bootstrap or windows_tools(cache)
    raw = (public / "manifest.json").read_bytes()
    release = verify(raw, key.public_key())
    config = {"url": url.rstrip("/"), "key": key.public_key().public_bytes_raw().hex()}
    from windows import write_runtime

    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as stage:
        tmp = Path(stage) / "client.zip"
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as out:
            write_runtime(out, host, release)
            for component, pkg in release["packages"].items():
                prefix = "K5/tools/" if component == "engine" else "K5/."
                with zipfile.ZipFile(public / (pkg["sha256"] + ".zip")) as archive:
                    for path in pkg["files"]:
                        out.writestr(prefix + path, archive.read(path))
            ui = release["windows_ui"]
            with zipfile.ZipFile(public / (ui["sha256"] + ".zip")) as archive:
                for path in ui["files"]:
                    out.writestr("K5/" + path, archive.read(path))
            # The updater trusts this ZIP's installed revision. Include every signed map member.
            if maps_pkg := release.get("maps"):
                with zipfile.ZipFile(public / (maps_pkg["sha256"] + ".zip")) as archive:
                    for path in maps_pkg["files"]:
                        out.writestr("K5/." + path, archive.read(path))
            out.writestr("K5/tools/private-mods-v1", b"1")
            out.write(bootstrap, "K5/eidos.exe")
            out.writestr("K5/tools/channel.json", encode(config))
            out.writestr("K5/" + STATE, raw)
        tmp.replace(dest)
