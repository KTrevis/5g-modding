"""GitHub-hosted release stages. Never upload the runner's private working directory."""
import ast
import base64
from contextlib import contextmanager
import hashlib
import json
import os
from pathlib import Path
import re
import runpy
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
from urllib.request import urlopen

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from rich.console import Console
import ci_inputs
import native
import release
from client_config import check_channel, deploy_home
from manifest import verify

HOME = deploy_home()
ROOT = native.ROOT
OUT = HOME / "build"
CHANNEL = HOME / "channel.json"
STAGE = HOME / "stage"
PUBLIC = STAGE / "packages"
FILES = STAGE / "installers"
CONFIG = HOME / "config.json"
DESKTOP = {name: "linux-" + arch for name, arch in native.LINUX_ARCH.items()}
DESKTOP["macos"] = "macos-arm64"
PLATFORMS = {"windows": "windows.zip", "macos": "macos.zip", "linux": "linux.AppImage",
             "linux-aarch64": "linux-aarch64.AppImage", "android": "android.apk", "ios": "ios.ipa"}
NAMES = list(PLATFORMS.values())
FULL = frozenset([*PLATFORMS, "web"])


def signing_key(config):
    key = Ed25519PrivateKey.from_private_bytes(base64.b64decode(os.environ.pop("KANTO_SIGNING_KEY"), validate=True))
    if key.public_key().public_bytes_raw().hex() != config["channel"]["key"]:
        raise ValueError("Wrong signing key for the installed channel")
    return key


@contextmanager
def remote(config):
    with tempfile.TemporaryDirectory() as tmp:
        key = Path(tmp) / "key"
        known = Path(tmp) / "hosts"
        key.write_text(os.environ.pop("KANTO_SSH_KEY").strip() + "\n")
        key.chmod(0o600)
        known.write_text(config["known_hosts"])
        yield ["ssh", "-F", "/dev/null", "-i", str(key), "-oBatchMode=yes", "-oIdentitiesOnly=yes",
               "-oStrictHostKeyChecking=yes", f"-oUserKnownHostsFile={known}", "-p", str(config["port"]),
               config["target"]]


@contextmanager
def timed(label):
    start = time.monotonic()
    try:
        yield
    finally:
        line = f"{label}: {time.monotonic() - start:.1f} s"
        print(line, flush=True)
        if summary := os.getenv("GITHUB_STEP_SUMMARY"):
            with open(summary, "a") as out:
                print("-", line, file=out)


def init(config, *, inputs=True):
    CONFIG.write_text(json.dumps(config))
    CHANNEL.write_text(json.dumps(config["channel"]))
    check_channel(CHANNEL)
    if not inputs:
        return
    with remote(config) as ssh:
        raw = subprocess.check_output(ssh + ["inputs"])
    if hashlib.sha256(raw).hexdigest() != config["inputs"]:
        raise ValueError("The private input archive changed")
    ci_inputs.restore(raw, Path(os.environ["KANTO_INPUTS"]))


def windows_baseline(bundle, public, key):
    """Reuse only content authenticated by this run's signed offline manifest."""
    public.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(bundle) as archive:
        data = verify(archive.read("manifest.json"), key.public_key())
        if data["mods_git"] != os.environ["GITHUB_SHA"] or "engine" in data["packages"]:
            raise ValueError("Unexpected baseline revision or engine")
        packages = list(data["packages"].values())
        if "maps" in data:
            packages.append(data["maps"])
        for pkg in packages:
            name = pkg["sha256"] + ".zip"
            raw = archive.read(name)
            if len(raw) != pkg["size"] or hashlib.sha256(raw).hexdigest() != pkg["sha256"]:
                raise ValueError("Damaged baseline package")
            (public / name).write_bytes(raw)
    return data


def script_targets(base, path, functions):
    """Limit a build to known functions only when all other code is unchanged."""
    def split(raw):
        tree = ast.parse(raw)
        selected = {node.name: ast.dump(node) for node in tree.body
                    if isinstance(node, ast.FunctionDef) and node.name in functions}
        tree.body = [node for node in tree.body
                     if not (isinstance(node, ast.FunctionDef) and node.name in selected)]
        # The Windows runtime writer used to import resources directly.
        for node in tree.body:
            if isinstance(node, ast.ImportFrom) and node.module == "native":
                for item in node.names:
                    if item.name == "installer_resources":
                        item.name = "resources"
        return ast.dump(tree), selected

    old, before = split(subprocess.check_output(["git", "show", f"{base}:{path}"], cwd=ROOT))
    new, after = split((ROOT / path).read_bytes())
    if old != new:
        return {"windows"} if path == "updates/windows.py" else FULL
    builds = set()
    for name, targets in functions.items():
        if before.get(name) != after.get(name):
            builds.update(targets)
    return builds


def affected(old, new, paths):
    """Return a union of required builds. Unknown inputs invalidate all targets."""
    if (old.get("packages", {}).get("engine", {}).get("engine_version") != new["min_engine"]
            or not all(old.get(k) for k in ("android", "windows_bootstrap", "windows_ui", "windows_assets"))
            or not set(DESKTOP.values()) <= old.get("desktop", {}).keys()
            or any(old.get(k) != new.get(k) for k in ("api", "format", "roms", "min_engine"))
            or not set(old["mods"]).issubset(new["mods"])):
        return FULL
    changed = set(new["mods"]) - set(old["mods"])
    if changed and any(name.split("/")[1] in changed for _, name in native.resources(new["mods"])):
        return FULL
    shipped = set()
    for data in (old, new):
        for name in data["mods"]:
            shipped.update(data["packages"][name]["files"])
        shipped.update(data.get("maps", {}).get("files", []))
    tooling = {".github/workflows/release.yml", "scripts/release/upload", "scripts/release/deploy",
               "updates/ci_release.py", "updates/ci_artifacts.py", "updates/mods.txt",
               "updates/changelog.json", "updates/reports.json", "mods/navdex/tools/item.py"}
    platform_paths = {
        "eidos/host/pick_mobile.c": {"android", "ios"}, "eidos/host/pick_ios.m": {"ios"},
        "eidos/host/ios_view.m": {"ios"}, "eidos/host/kanto_win.c": {"windows"},
        "eidos/host/switch2_apple.m": {"ios", "macos"},
        "eidos/host/switch2_usb_mac.m": {"macos"}, "eidos/host/switch2.plist": {"macos"},
        "eidos/install/picker_mac.m": {"macos"}, "eidos/launcher/src-tauri/icons/icon.icns": {"macos"},
        "eidos/host/switch2_bridge.c": {"windows", "android", *native.LINUX_ARCH},
        "eidos/host/nintendo.cmake": {"windows", *native.LINUX_ARCH},
        "updates/bootstrap.c": {"windows"}, "updates/core/src/android.rs": {"android"},
        "updates/core/src/desktop.rs": {"macos", *native.LINUX_ARCH},
        "updates/core/src/bootstrap.rs": {"windows"}, "updates/core/src/launcher.rs": {"windows"},
    }
    package_functions = {
        "updates/native.py": {"installer_resources": {"windows-zip"}, "bundle": {"windows-zip"},
                              "mac_app": {"macos"}},
        "updates/windows.py": {"write_runtime": {"windows-zip"}},
        "updates/release.py": {"client_zip": {"windows-zip"}, "add_navdex": {"windows-zip"},
                               "android_package": {"android"}, "windows_tools": {"windows"},
                               "windows_packages": {"windows"}, "add_windows_engine": {"windows"},
                               "desktop_package": set(DESKTOP)},
    }
    builds = set()
    for path in paths:
        if (path in tooling or path.startswith("wiki/") or path.endswith(".md")
                or re.fullmatch(r"mods/[^/]+/tests?/.+\.lua", path)
                or re.fullmatch(r"updates/test_\w+\.py", path)):
            continue
        if path in shipped and (not path.endswith("/eidos_mod.json") or path.split("/")[1] in changed):
            continue
        if path.endswith(".delta") and path.startswith(("assets/heartgold/map-patches/",
                                                       "assets/heartgold/asset-patches/")):
            continue
        if path.startswith("mods/navdex/a/") and path.replace("/navdex/", "/kanto/") in shipped:
            continue
        if path in package_functions:
            builds.update(script_targets(old["mods_git"], path, package_functions[path]))
        elif path.startswith("eidos/web/"):
            if not path.endswith((".js", ".html")) and path != "eidos/web/serve.py":
                builds.add("web")
        elif path in platform_paths:
            builds.update(platform_paths[path])
        elif path.startswith("eidos/android/"):
            builds.add("android")
        elif path.startswith("eidos/ios/"):
            builds.add("ios")
        elif path.startswith("eidos/linux/"):
            builds.update(native.LINUX_ARCH)
        elif path.startswith("eidos/host/nintendo/"):
            builds.update({"windows", *native.LINUX_ARCH})
        elif path.startswith(("updates/core/", "eidos/host/")):
            builds.update(PLATFORMS)
        else:
            return FULL
    if "windows" in builds:
        builds.discard("windows-zip")
    return builds


def plan(config, data, key):
    event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_bytes())
    if ("[force_full_rebuild]" in (event["release"].get("body") or "")
            or os.getenv("FORCE_FULL_REBUILD", "").lower() == "true"):
        return FULL, "manual override", ""
    try:
        with urlopen(config["channel"]["url"] + "/manifest.json", timeout=30) as response:
            raw = response.read(2 << 20)
        old = verify(raw, key.public_key())
        base = old["mods_git"]
        if not re.fullmatch("[0-9a-f]{40}", base) or data["mods_git"] != os.environ["GITHUB_SHA"]:
            return FULL, "unknown revision", ""
        subprocess.run(["git", "merge-base", "--is-ancestor", base, "HEAD"], cwd=ROOT, check=True)
        diff = subprocess.check_output(["git", "diff", "--no-renames", "--name-only", "-z", base, "HEAD"],
                                       cwd=ROOT)
        builds = affected(old, data, os.fsdecode(diff).split("\0")[:-1])
    except (OSError, ValueError, KeyError, TypeError, SyntaxError, subprocess.CalledProcessError):
        return FULL, "production baseline unavailable", ""
    return builds, base, hashlib.sha256(raw).hexdigest()


def baseline(config):
    key = signing_key(config)
    data = release.build(None, PUBLIC, key, relay_port=config["relay_port"])
    builds, base, digest = plan(config, data, key)
    platforms = sorted(builds.intersection(PLATFORMS))
    reuse = [name for platform, name in PLATFORMS.items() if platform not in builds]
    summary = f"Build: {', '.join(sorted(builds)) or 'content only'}. Reuse: {', '.join(reuse) or 'none'}. Base: {base}"
    print(summary)
    with open(os.environ["GITHUB_OUTPUT"], "a") as out:
        print(f"platforms={json.dumps(platforms)}\nprevious={digest}\nreuse={json.dumps(reuse)}", file=out)
        print(f"repack={int('windows-zip' in builds)}", file=out)
        print(f"base={base if digest and builds != FULL else ''}", file=out)
        print(f"web={int('web' in builds)}", file=out)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as out:
        print(summary, file=out)
    native.bundle(CHANNEL, OUT, PUBLIC, data)


def package(platform, config):
    FILES.mkdir(parents=True, exist_ok=True)
    PUBLIC.mkdir(parents=True, exist_ok=True)
    os.environ.update(KANTO_GLITCHTIP_HOST=config["host"], KANTO_GLITCHTIP_DSN=config["dsn"])
    number = int(os.environ["GITHUB_RUN_NUMBER"]) + config["offset"]
    if not 301 < number <= 9999:
        raise ValueError("Invalid mobile version")
    if platform == "android":
        # Sign the non-debuggable release variant with the installed APK's original identity.
        store = HOME / "android.keystore"
        with os.fdopen(os.open(store, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600), "wb") as f:
            f.write(base64.b64decode(os.environ.pop("KANTO_ANDROID_KEYSTORE"), validate=True))
        os.environ.update(EIDOS_KEYSTORE=str(store), EIDOS_KEY_ALIAS="androiddebugkey",
                          EIDOS_KEYSTORE_PASSWORD="android", EIDOS_KEY_PASSWORD="android")
    if platform == "windows":
        key = signing_key(config)
    else:
        with timed(f"{platform} host"):
            native.clients({platform}, CHANNEL, OUT, mobile_build=number, prebuilt=True)
    if platform == "ios":
        with tempfile.TemporaryDirectory() as tmp:
            app = Path(tmp) / "Payload/eidos.app"
            app.parent.mkdir()
            shutil.copytree(OUT / "ios/eidos.app", app)
            for notice in ("LICENSE", "LICENSE-MIT", "LEGAL.md", "GAMESPY-LICENSE.txt"):
                shutil.copy2(native.EIDOS / notice, app / notice)
            subprocess.run(["zip", "-qry", FILES / "ios.ipa", "Payload"], cwd=tmp, check=True)
        return
    if platform == "windows":
        import windows
        cache = HOME / "cache"
        with timed("Verify signed content"):
            data = windows_baseline(OUT / "onboarding.zip", PUBLIC, key)
        with timed("Windows engine and importer"):
            host = windows.engine(cache, OUT)
        with timed("Windows bootstrap"):
            bootstrap = release.windows_tools(cache)
        with timed("Windows packages and installer"):
            release.stamp(data)
            engine = json.loads((ROOT / "updates/engine.json").read_bytes())
            release.add_windows_engine(data, host, PUBLIC, engine["current"])
            data.update(release.windows_packages(PUBLIC, cache, data["mods"], bootstrap=bootstrap))
            release.write_manifest(PUBLIC, key, data)
            release.client_zip(host, FILES / "windows.zip", PUBLIC, key, config["channel"]["url"], cache,
                               bootstrap=bootstrap)
        return
    if platform == "android":
        pkg = release.android_package(PUBLIC, number, False, build_tools="35.0.0")
        if pkg["certificate"] != config["certificate"]:
            raise ValueError("Wrong Android signing certificate")
        shutil.copyfile(ROOT / "eidos/android/app/build/outputs/apk/release/app-release.apk", FILES / "android.apk")
    else:
        if platform == "macos":
            app = native.mac_app(OUT / "eidos/host")
            subprocess.run(["ditto", "-c", "-k", "--keepParent", app, FILES / "macos.zip"], check=True)
        else:
            app = OUT / platform / f"Kanto-Linux-{native.LINUX_ARCH[platform]}.AppImage"
            shutil.copyfile(app, FILES / (platform + ".AppImage"))
        with zipfile.ZipFile(OUT / "onboarding.zip") as bundle:
            revision = json.loads(bundle.read("manifest.json"))["release"]["revision"]
        target, meta = release.desktop_package(PUBLIC, platform, app, revision)
        pkg = {target: meta}
    (STAGE / (platform + ".json")).write_text(json.dumps(pkg))


def check_windows_maps(installer, package, maps):
    """The bootstrap trusts the preinstalled revision, even on an offline first launch."""
    with zipfile.ZipFile(installer) as client, zipfile.ZipFile(package) as signed:
        if len(client.namelist()) != len(set(client.namelist())):
            raise ValueError("Duplicate file in Windows installer")
        for name in maps["files"]:
            path = "K5/." + name
            if path not in client.NameToInfo or client.read(path) != signed.read(name):
                raise ValueError(f"Windows installer differs from signed maps: {name}")


def repack_windows(key, data, url):
    """Reuse the signed Windows binaries, but rebuild the ZIP from this run's content."""
    with urlopen(url + "/manifest.json", timeout=30) as response:
        raw = response.read(2 << 20)
    if hashlib.sha256(raw).hexdigest() != os.environ["EXPECTED_MANIFEST"]:
        raise ValueError("Production changed before Windows packaging")
    old = verify(raw, key.public_key())
    data["packages"]["engine"] = old["packages"]["engine"]
    for field in ("windows_ui", "windows_bootstrap", "windows_assets"):
        data[field] = old[field]
    for pkg in (data["packages"]["engine"], data["windows_ui"], data["windows_bootstrap"], data["windows_assets"]):
        name = pkg["sha256"] + ".zip"
        with urlopen(url + "/" + name, timeout=120) as response:
            payload = response.read(pkg["size"] + 1)
        if len(payload) != pkg["size"] or hashlib.sha256(payload).hexdigest() != pkg["sha256"]:
            raise ValueError("Damaged Windows package")
        (PUBLIC / name).write_bytes(payload)
    release.write_manifest(PUBLIC, key, data)
    installer = FILES / "windows.zip"
    with tempfile.TemporaryDirectory() as tmp:
        bootstrap = Path(tmp) / "eidos.exe"
        with zipfile.ZipFile(PUBLIC / (data["windows_bootstrap"]["sha256"] + ".zip")) as z:
            bootstrap.write_bytes(z.read("eidos.exe"))
        with zipfile.ZipFile(installer) as previous:
            release.client_zip(previous, installer, PUBLIC, key, url, None, bootstrap=bootstrap)


def assemble(key, platforms, *, repack_url=None):
    if not set(platforms) <= PLATFORMS.keys() or (repack_url and "windows" in platforms):
        raise ValueError("Invalid native build selection")
    if "windows" in platforms:
        data = verify((PUBLIC / "manifest.json").read_bytes(), key.public_key())
    else:
        data = windows_baseline(OUT / "onboarding.zip", PUBLIC, key)
        if repack_url:
            repack_windows(key, data, repack_url.rstrip("/"))
    if data["mods_git"] != os.environ["GITHUB_SHA"]:
        raise ValueError("Unexpected game revision")
    if "windows" in platforms or repack_url:
        if "engine" not in data["packages"]:
            raise ValueError("Missing Windows engine")
        if maps := data.get("maps"):
            check_windows_maps(FILES / "windows.zip", PUBLIC / (maps["sha256"] + ".zip"), maps)
    if "android" in platforms:
        data["android"] = json.loads((STAGE / "android.json").read_bytes())
    # The publisher merges omitted targets from the pinned production manifest.
    for platform, target in DESKTOP.items():
        if platform in platforms:
            meta = json.loads((STAGE / (platform + ".json")).read_bytes())
            if set(meta) != {target}:
                raise ValueError(f"Unexpected desktop target for {platform}")
            data.setdefault("desktop", {}).update(meta)
    release.write_manifest(PUBLIC, key, data)
    packages = list(data["packages"].values()) + list(data.get("desktop", {}).values())
    for name in ("android", "windows_ui", "windows_bootstrap", "windows_assets", "maps"):
        if name in data:
            packages.append(data[name])
    for package_info in packages:
        path = PUBLIC / (package_info["sha256"] + ".zip")
        if path.stat().st_size != package_info["size"] or hashlib.sha256(path.read_bytes()).hexdigest() != path.stem:
            raise ValueError("Damaged update package")


def publish(config):
    key = signing_key(config)
    data = verify((PUBLIC / "manifest.json").read_bytes(), key.public_key())
    deploy = runpy.run_path(str(ROOT / "scripts/release/deploy"))
    with remote(config) as ssh:
        deploy["publish"](ssh, PUBLIC, data, key, None, Console(), restricted=True,
                          expected_manifest=os.environ.get("EXPECTED_MANIFEST") or None)
    with urlopen(config["channel"]["url"] + "/manifest.json", timeout=30) as response:
        if response.read(2 << 20) != (PUBLIC / "manifest.json").read_bytes():
            raise ValueError("The public manifest differs from the signed release")


if __name__ == "__main__":
    action = sys.argv[1]
    HOME.mkdir(parents=True, exist_ok=True)
    config = json.loads(os.environ.pop("KANTO_CONFIG") if action in ("init", "publish", "assemble") else CONFIG.read_bytes())
    if action == "init":
        init(config, inputs=os.getenv("KANTO_NEEDS_INPUTS") != "false")
    elif action == "module":
        with timed("Shared native WASM"):
            native.build64(CHANNEL, OUT)
    elif action == "baseline":
        baseline(config)
    elif action == "assemble":
        for name in NAMES:
            if not (FILES / name).stat().st_size:
                raise ValueError(f"Empty installer: {name}")
        assemble(signing_key(config), json.loads(os.environ["BUILD_PLATFORMS"]),
                 repack_url=config["channel"]["url"] if os.environ["REPACK_WINDOWS"] == "1" else None)
    elif action == "publish":
        publish(config)
    elif action in ("windows", *native.LINUX_ARCH, "macos", "ios", "android"):
        package(action, config)
    else:
        sys.exit("Unknown release stage")
