"""Validation of the single signed release used by every client."""
import json
import re
import changelog
import roms

ENGINE = ("game.exe", "SDL3.dll")
TOOLS_ENGINE = tuple("tools/" + name for name in ENGINE)
WINDOWS_UI = ["tools/ui/" + name for name in ("SDL3.dll", "buttons.png", "home.png", "launcher.dll", "setup.png")]
STATE = "tools/installed.json"
MAX_PACKAGE = 128 << 20


def encode(obj):
    return json.dumps(obj, sort_keys=True, separators=(",", ":")).encode()


def validate_reports(config):
    flags = {"enabled", "lua", "freeze", "location", "context"}
    if (not isinstance(config, dict) or set(config) != flags | {"history"}
            or any(type(config[k]) is not bool for k in flags)
            or type(config["history"]) is not int or not 0 <= config["history"] <= 50):
        raise ValueError("Invalid crash report settings")
    return config


def verify(raw, key, *, previous=False, legacy=False):
    envelope = json.loads(raw)
    if not legacy and "engine6" in envelope:
        envelope = envelope["engine6"]
    data = envelope["release"]
    key.verify(bytes.fromhex(envelope["signature"]), encode(data))
    # Only the publisher can read the original mods-only channel. Never
    # inherit native packages from an older format or relax client checks.
    if previous and data["format"] == 2 and set(data) == {
        "api", "format", "mods", "packages", "platform", "relay_port", "revision", "version"
    } and "engine" not in data["packages"]:
        data = dict(data, format=3, min_engine=1)
    if data["format"] != 3 or data["platform"] != "all" or data["api"] != 7:
        raise ValueError("Unsupported release")
    changelog.validate(data.get("changelog", []))
    if "reports" in data:
        validate_reports(data["reports"])
    minimum = data["min_engine"]
    if type(minimum) is not int or not 1 <= minimum <= 0xffffffff:
        raise ValueError("Invalid minimum engine version")
    if roms.validate(data.get("roms", [])) and minimum < 4:
        raise ValueError("Additional ROMs require engine 4")
    native = {"engine"} if "engine" in data["packages"] else set()
    if native and data["packages"]["engine"]["engine_version"] < minimum:
        raise ValueError("Rebuild Windows with the required engine version")
    if not 1 <= data.get("relay_port", 4141) <= 65535:
        raise ValueError("Invalid relay port")
    for name in data["mods"]:
        if name == "engine" or not re.fullmatch("[a-z0-9][a-z0-9_-]*", name):
            raise ValueError("Invalid mod id")
    if set(data["packages"]) != native.union(data["mods"]):
        raise ValueError("Incomplete release")
    for field in ("android", "windows_bootstrap", "windows_assets"):
        if field not in data:
            continue
        pkg = data[field]
        if (type(pkg["size"]) is not int or not 0 < pkg["size"] <= MAX_PACKAGE
                or not re.fullmatch("[a-f0-9]{64}", pkg["sha256"])):
            raise ValueError("Invalid application package")
        if field == "android":
            if (pkg["files"] != ["Kanto.apk"] or type(pkg["version"]) is not int
                    or not 1 <= pkg["version"] <= 2_100_000_000
                    or not re.fullmatch("[a-f0-9]{64}", pkg["certificate"])):
                raise ValueError("Invalid Android package")
        elif not native:
            raise ValueError("Missing Windows engine")
        elif field == "windows_bootstrap" and pkg["files"] != ["eidos.exe"]:
            raise ValueError("Invalid bootstrap")
        elif field == "windows_assets":
            files = pkg["files"]
            if (not files or len(set(p.lower() for p in files)) != len(files)
                    or any(not re.fullmatch(r"mods/([a-z0-9_-]+/profile-defaults[.]ini|kanto/wb_sound_data[.]sdat/(sdat[.]txt|[a-zA-Z0-9_-]+[.](swar|sbnk|sseq)))", p) for p in files)):
                raise ValueError("Invalid Windows resources")
    if "windows_ui" in data:
        ui = data["windows_ui"]
        if (not native or ui["files"] != WINDOWS_UI or not 0 < ui["size"] <= MAX_PACKAGE
                or not re.fullmatch("[a-f0-9]{64}", ui["sha256"])):
            raise ValueError("Invalid native Windows launcher")
    for target, app in data.get("desktop", {}).items():
        paths = app["files"]
        if (target not in ("macos-arm64", "macos-x86_64", "linux-x86_64", "linux-aarch64")
                or not 0 < app["revision"] <= data["revision"]
                or not 0 < app["size"] <= MAX_PACKAGE or not re.fullmatch("[a-f0-9]{64}", app["sha256"])
                or len(set(p.lower() for p in paths)) != len(paths)):
            raise ValueError("Invalid desktop release")
        if target.startswith("linux-"):
            if paths != ["Kanto.AppImage"]:
                raise ValueError("Invalid AppImage path")
        elif (not {"Eidos.app/Contents/MacOS/eidos", "Eidos.app/Contents/Info.plist"}.issubset(paths)
              or any(not p.startswith("Eidos.app/Contents/") or any(
                  not re.fullmatch(r"[a-zA-Z0-9_-][a-zA-Z0-9_.-]*", part) or part.endswith(".")
                  for part in p.split("/")) for p in paths)):
            raise ValueError("Invalid macOS bundle")
    seen = set()
    for name, pkg in data["packages"].items():
        if not re.fullmatch("[a-f0-9]{64}", pkg["sha256"]) or not 0 < pkg["size"] <= MAX_PACKAGE:
            raise ValueError("Invalid package")
        paths = pkg["files"]
        if name == "engine":
            if set(paths) != set(ENGINE):
                raise ValueError("Invalid runtime package")
        elif f"mods/{name}/eidos_mod.json" not in paths:
            raise ValueError("Missing mod metadata")
        for path in paths:
            if name != "engine" and not path.startswith(f"mods/{name}/"):
                raise ValueError("Wrong mod directory")
            license_file = name == "followers" and re.fullmatch(
                r"mods/followers/license_history/LICENSE\.(CC_BY-NC_4|PMDCollab_[12])\.md", path)
            localized = re.fullmatch(r"mods/[a-z0-9_-]+/strings\.[a-z]{2}\.txt", path)
            if path.lower() in seen or not (
                license_file or localized or re.fullmatch(r"[a-zA-Z0-9_/-]+\.[a-zA-Z0-9_]+", path)
            ):
                raise ValueError("Unsafe file name " + path)
            seen.add(path.lower())
    return data
