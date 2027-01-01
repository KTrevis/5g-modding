"""GitHub-hosted release stages. Never upload the runner's private working directory."""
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
DESKTOP_TARGETS = {"linux-x86_64", "linux-aarch64", "macos-arm64"}
NAMES = ["windows.zip", "macos.zip", "linux.AppImage", "linux-aarch64.AppImage", "android.apk", "ios.ipa"]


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


def rebuild_reason(old, new, paths):
    """Only reuse clients for changes delivered by the signed content channel."""
    if (old.get("packages", {}).get("engine", {}).get("engine_version") != new["min_engine"]
            or not all(old.get(k) for k in ("android", "windows_bootstrap", "windows_ui", "windows_assets"))
            or not DESKTOP_TARGETS <= old.get("desktop", {}).keys()):
        return "missing or incompatible native packages"
    for field in ("api", "format", "roms", "min_engine"):
        if old.get(field) != new.get(field):
            return "changed " + field
    # The offline installer also carries files outside signed mod and map packages.
    if not set(old["mods"]).issubset(new["mods"]):
        return "removed mod"
    changed = set(new["mods"]) - set(old["mods"])
    if changed and any(name.split("/")[1] in changed
                       for _, name in native.resources(new["mods"])):
        return "new installer resources"
    shipped = set()
    for data in (old, new):
        for name in data["mods"]:
            shipped.update(data["packages"][name]["files"])
        shipped.update(data.get("maps", {}).get("files", []))
    tooling = {".github/workflows/release.yml", "scripts/release/upload", "scripts/release/deploy",
               "updates/ci_release.py", "updates/ci_artifacts.py", "updates/release.py", "updates/mods.txt",
               "updates/changelog.json", "updates/reports.json"}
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
        return "unclassified change outside content packages"
    return None


def plan(config, data, key):
    event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_bytes())
    if ("[force_full_rebuild]" in (event["release"].get("body") or "")
            or os.getenv("FORCE_FULL_REBUILD", "").lower() == "true"):
        return "full", "manual override", ""
    try:
        with urlopen(config["channel"]["url"] + "/manifest.json", timeout=30) as response:
            raw = response.read(2 << 20)
        old = verify(raw, key.public_key())
        base = old["mods_git"]
        if not re.fullmatch("[0-9a-f]{40}", base) or data["mods_git"] != os.environ["GITHUB_SHA"]:
            return "full", "unknown revision", ""
        subprocess.run(["git", "merge-base", "--is-ancestor", base, "HEAD"], cwd=ROOT, check=True)
        diff = subprocess.check_output(["git", "diff", "--no-renames", "--name-only", "-z", base, "HEAD"],
                                       cwd=ROOT)
        reason = rebuild_reason(old, data, os.fsdecode(diff).split("\0")[:-1])
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError):
        return "full", "production baseline unavailable", ""
    if reason:
        return "full", reason, ""
    return "content", "compatible changes since " + base, hashlib.sha256(raw).hexdigest()


def baseline(config):
    key = signing_key(config)
    data = release.build(None, PUBLIC, key, relay_port=config["relay_port"])
    mode, reason, digest = plan(config, data, key)
    print(f"Release mode: {mode} ({reason})")
    with open(os.environ["GITHUB_OUTPUT"], "a") as out:
        print(f"mode={mode}\nprevious={digest}", file=out)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as out:
        print(f"**{mode}** — {reason}", file=out)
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


def assemble(key, full):
    if not full:
        data = windows_baseline(OUT / "onboarding.zip", PUBLIC, key)
        release.write_manifest(PUBLIC, key, data)
    data = verify((PUBLIC / "manifest.json").read_bytes(), key.public_key())
    if data["mods_git"] != os.environ["GITHUB_SHA"]:
        raise ValueError("Unexpected game revision")
    if full:
        for name in NAMES:
            if not (FILES / name).stat().st_size:
                raise ValueError(f"Empty installer: {name}")
        if maps := data.get("maps"):
            check_windows_maps(FILES / "windows.zip", PUBLIC / (maps["sha256"] + ".zip"), maps)
        data["android"] = json.loads((STAGE / "android.json").read_bytes())
        data["desktop"] = {}
        for platform in (*native.LINUX_ARCH, "macos"):
            data["desktop"].update(json.loads((STAGE / (platform + ".json")).read_bytes()))
        if set(data["desktop"]) != DESKTOP_TARGETS or "engine" not in data["packages"]:
            raise ValueError("Incomplete native update")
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
    elif action == "assemble" and sys.argv[2] in ("full", "content", "check"):
        assemble(signing_key(config), sys.argv[2] != "content")
    elif action == "publish":
        publish(config)
    elif action in ("windows", *native.LINUX_ARCH, "macos", "ios", "android"):
        package(action, config)
    else:
        sys.exit("Unknown release stage")
