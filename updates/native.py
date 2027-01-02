"""One Eidos module per local build, shared by every requested host."""

import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

from client_config import deploy_home, glitchtip_dsn, verify_client

ROOT = Path(__file__).resolve().parents[1]
EIDOS = ROOT / "eidos"
LINUX_ARCH = {"linux": "x86_64", "linux-aarch64": "aarch64"}
DEFAULT_MODS = (ROOT / "updates/mods.txt").read_text().split()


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


def web_mounts(manifest):
    """Route generated archives that belong to a mod outside the campaign."""
    return {job["output"]: "mods/followers/" + job["output"]
            for job in manifest["jobs"] if job["module"] == "followers"}


def imported_files():
    """ROM outputs rebuilt by the player's import or by its generators."""
    jobs = json.loads((ROOT / "updates/generators/recipes.json").read_text()).values()
    return {"mods/kanto/" + job["output"] for job in jobs if job["output"].startswith("a/")} | {
        "mods/kanto/" + line.split("  ", 1)[1]
        for manifest in (
            EIDOS / "launcher/src-tauri/src/heartgold.sha256",
            ROOT / "assets/heartgold/packs.sha256",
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


def rom_tables(extract):
    """Write the few Black tables the game's C includes, ignored by Git (aletheia/tools/gendata.py)."""
    sys.path.insert(0, str(ROOT / "aletheia/tools"))
    import gendata

    folder = Path(gendata.OUT_DIR)
    y9 = extract / "y9.bin"
    for name, (addr, size, region) in gendata.SPECS.items():
        dest = folder / (name + ".inc")
        if region == "twl" or dest.is_file():  # The DSi-only code is not in the port.
            continue
        if not y9.is_file():
            raise ValueError("Missing extracted Black data. Run ./scripts/game/play once, then build again.")
        if region == "arm9":
            source, base = extract / "arm9_dec.bin", 0x02004000
        elif region.startswith("arm9_autoload"):
            layout = json.loads((ROOT / "aletheia/layout/layout.json").read_text())
            block = next(b for b in layout["arm9"]["autoloads"]
                         if region == f"arm9_autoload{b['index']}_{b['kind']}")
            source = extract / "arm9_dec.bin"
            base = block["ram_start"] - block["src_offset"]
        else:
            number = int(region.removeprefix("ov"))
            source = extract / f"overlays_dec/y9_{number:04}.bin"
            base = int.from_bytes(y9.read_bytes()[number * 32 + 4 :][:4], "little")
        data = source.read_bytes()[addr - base :][:size]
        if len(data) != size:
            raise ValueError(f"Unexpected Black data - {source}")
        folder.mkdir(parents=True, exist_ok=True)
        dest.write_text(gendata.render(data, words=name.startswith(("microcode_", "words_")),
                                       halves=name.startswith("h16_"), raw=name.startswith("bytes_")))


def build64(channel, out, *, host=False, prebuilt=False):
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
    if os.getenv("GITHUB_ACTIONS"):
        args += ["--host-jobs", "3"]
    if not host:
        args.append("--module-only")
    elif prebuilt:
        args.append("--host-only")
    subprocess.run(args, cwd=ROOT, env=client_env(out), check=True)


def client_env(out):
    return dict(os.environ, CARGO_TARGET_DIR=str(out / "cargo"), KANTO_BUNDLE=str(out / "onboarding.zip"))


def clients(platforms, channel, out, *, mobile_build=None, android_version=None, android_debug=False,
            prebuilt=False):
    if not platforms:
        return
    if sys.platform != "darwin" and set(platforms) & {"macos", "ios"}:
        raise ValueError("Apple builds require macOS and Xcode.")
    common = ["--kanto-channel", str(channel)]
    base = out / "eidos"
    if prebuilt and not (base / "module/eidos_boot.wasm").is_file():
        raise ValueError("Missing shared native module")
    if not prebuilt or "macos" in platforms:
        build64(channel, out, host="macos" in platforms, prebuilt=prebuilt)
    env = client_env(out)
    for platform in (*LINUX_ARCH, "android", "ios"):
        if platform not in platforms:
            continue
        args = [
            sys.executable,
            EIDOS / ("linux" if platform in LINUX_ARCH else platform) / "build.py",
            "--module",
            base / "module/eidos_boot.wasm",
            "--build-dir",
            out / platform,
            *common,
        ]
        if platform in LINUX_ARCH:
            args += ["--arch", LINUX_ARCH[platform]]
        if os.getenv("GITHUB_ACTIONS"):
            args += ["--jobs", "3"]
        if platform == "android" and os.environ.get("ANDROID_NDK_HOME"):
            args.extend(["--ndk", os.environ["ANDROID_NDK_HOME"]])
        if platform == "ios":
            args.append("--device")
        target_env = env
        version = (android_version or mobile_build) if platform == "android" else mobile_build
        if version and platform in ("android", "ios"):
            target_env = dict(env, KANTO_MOBILE_BUILD=str(version))
            if platform == "android" and not android_debug:
                args.append("--release")
        subprocess.run(args, cwd=ROOT, env=target_env, check=True)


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
            # New maps ship before they are committed, like new Lua files.
            "--cached",
            "--others",
            "--exclude-standard",
            "--",
            "mods/kanto/a",
            "mods/kanto/*.rgba",
            "mods/kanto/kanto.dex",
            "mods/kanto/sprites/flight-wings.png",
            "mods/kanto/sprites/burrow.png",
            "mods/kanto/sprites/pond-splash.png",
            "mods/*/profile-defaults.ini",
            "mods/quality-of-life/a/0/0/2/*.msg",
            "mods/quality-of-life/a/0/2/4/677",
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


def maps(mods):
    """Our maps and images. ROM conversions, sounds and settings stay with the client build."""
    for path, name in resources(mods):
        if name.startswith("mods/kanto/") and not name.startswith("mods/kanto/wb_sound_data.sdat/"):
            yield path, name


def installer_resources(release):
    """Keep local files from shadowing the merged banks in the signed maps package."""
    packed = set(release.get("maps", {}).get("files", ()))
    for path, name in resources(release["mods"]):
        if name not in packed:
            yield path, name


def theme(home):
    builtin = Path(__file__).with_name("ui")
    private = home / "ui"
    for name in ("buttons.png", "setup.png", "home.png"):
        # Legacy private setup.png has only two columns and incompatible hit targets.
        custom = private / ("setup-pairs.png" if name == "setup.png" else name)
        yield (custom if name != "buttons.png" and custom.is_file() else builtin / name), "tools/ui/" + name


def import_recipes(archive, tmp):
    """Build identical offline converters for the launcher DLL and native apps."""
    import zipfile

    sys.path.insert(0, str(ROOT / "assets/heartgold"))
    import cache as assets
    for script, name in (("rom_patch.py", "recipe.zip"), ("hgss_library.py", "hgss.zip")):
        if inputs := os.environ.get("KANTO_INPUTS"):
            archive.write(Path(inputs) / name, name, zipfile.ZIP_STORED)
            continue
        path = Path(tmp) / name
        subprocess.run([assets.python(), Path(__file__).with_name(script), path], check=True)
        archive.write(path, name, zipfile.ZIP_STORED)


def bundle(channel, out, public, release):
    """Embed a signed offline baseline and a source-dependent IPKJ patch."""
    import tempfile
    import zipfile

    out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        target = Path(tmp) / "onboarding.zip"
        with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
            import_recipes(z, tmp)
            z.write(public / "manifest.json", "manifest.json")
            for name in release["mods"]:
                digest = release["packages"][name]["sha256"]
                z.write(public / (digest + ".zip"), digest + ".zip", zipfile.ZIP_STORED)
            if pkg := release.get("maps"):
                name = pkg["sha256"] + ".zip"
                z.write(public / name, name, zipfile.ZIP_STORED)
            for path, name in installer_resources(release):
                z.write(path, name)
            for path, name in theme(channel.parent):
                z.write(path, name)
        target.replace(out / "onboarding.zip")


def mac_app(host):
    """Make a relocatable app, including the SDL library selected by CMake."""
    import plistlib
    import shutil
    import tempfile

    version = re.search(r"project\(eidos VERSION ([0-9.]+)", (EIDOS / "CMakeLists.txt").read_text())[1]
    app = host.parent / "K5.app"
    with tempfile.TemporaryDirectory(dir=host.parent) as tmp:
        stage = Path(tmp) / app.name
        contents = stage / "Contents"
        resources = contents / "Resources"
        binary = contents / "MacOS/eidos"
        binary.parent.mkdir(parents=True)
        resources.mkdir()
        shutil.copy2(host / "eidos", binary)
        subprocess.run(["strip", "-x", binary], check=True)
        shutil.copy2(EIDOS / "launcher/src-tauri/icons/icon.icns", resources)
        shutil.copy2(EIDOS / "LICENSE", resources / "Eidos.txt")
        for notice in ("LICENSE-MIT", "LEGAL.md", "GAMESPY-LICENSE.txt"):
            shutil.copy2(EIDOS / notice, resources / notice)
        shutil.copy2(host / "_deps/yoga-src/LICENSE", resources / "Yoga.txt")
        shutil.copy2(host / "_deps/lua54-src/doc/readme.html", resources / "Lua.html")
        info = dict(CFBundleExecutable="eidos", CFBundleIconFile="icon.icns",
                    CFBundleIdentifier="org.projectholon.eidos.kanto", CFBundleName="K5",
                    CFBundlePackageType="APPL", CFBundleShortVersionString=version,
                    CFBundleVersion=version, NSHighResolutionCapable=True)
        info.update(plistlib.loads((EIDOS / "host/switch2.plist").read_bytes()))
        shutil.copy2(EIDOS / "host/wavebird.LICENSE", resources / "WaveBird.txt")
        (contents / "Info.plist").write_bytes(plistlib.dumps(info))
        links = subprocess.check_output(["otool", "-L", binary], text=True)
        for line in links.splitlines()[1:]:
            linked = line.strip().split(" (compatibility", 1)[0]
            if linked.startswith(("/usr/lib/", "/System/Library/")):
                continue
            if not Path(linked).name.startswith("libSDL3"):
                raise ValueError(f"Unexpected macOS runtime dependency - {linked}")
            sdl = next(line.split("=", 1)[1] for line in (host / "CMakeCache.txt").read_text().splitlines()
                       if line.startswith("_sdl3:FILEPATH="))
            library = Path(sdl).resolve()
            dest = contents / "Frameworks" / Path(linked).name
            dest.parent.mkdir(exist_ok=True)
            shutil.copyfile(library, dest)
            license_path = library.parent.parent / "LICENSE.txt"
            if not license_path.is_file():
                license_path = library.parent.parent / "share/licenses/SDL3/LICENSE.txt"
            if license_path.is_file():
                shutil.copyfile(license_path, resources / "SDL3.txt")
            # SDL's Switch 2 driver links Homebrew libusb on macOS.
            deps = subprocess.check_output(["otool", "-L", library], text=True)
            for dep in deps.splitlines()[2:]:
                path = Path(dep.strip().split(" (compatibility", 1)[0])
                if not path.name.startswith("libusb-1.0."):
                    continue
                usb = dest.parent / path.name
                shutil.copyfile(path, usb)
                shutil.copyfile(path.parent.parent / "COPYING", resources / "libusb.txt")
                local = "@loader_path/" + usb.name
                subprocess.run(["install_name_tool", "-id", local, usb], check=True)
                subprocess.run(["install_name_tool", "-change", path, local, dest], check=True)
                subprocess.run(["codesign", "--force", "--sign", "-", usb], check=True)
            new = "@executable_path/../Frameworks/" + dest.name
            subprocess.run(["install_name_tool", "-id", new, dest], check=True)
            subprocess.run(["install_name_tool", "-change", linked, new, binary], check=True)
            subprocess.run(["codesign", "--force", "--sign", "-", dest], check=True)
        verify_client(binary.read_bytes(), "macos", glitchtip_dsn(deploy_home()))
        subprocess.run(["codesign", "--force", "--sign", "-", stage], check=True)
        subprocess.run(["codesign", "--verify", "--deep", "--strict", stage], check=True)
        if app.exists():
            app.rename(Path(tmp) / "previous.app")
        stage.rename(app)
    return app
