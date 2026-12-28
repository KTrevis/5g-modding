"""Validation of the single signed release used by every client."""
import json
import re

ENGINE = ("game.exe", "SDL3.dll")
TOOLS_ENGINE = tuple("tools/" + name for name in ENGINE)
WINDOWS_UI = ["tools/ui/" + name for name in ("SDL3.dll", "buttons.png", "home.png", "launcher.dll", "setup.png")]
STATE = "tools/installed.json"
MAX_PACKAGE = 128 << 20


def encode(obj):
    return json.dumps(obj, sort_keys=True, separators=(",", ":")).encode()


def verify(raw, key):
    envelope = json.loads(raw)
    data = envelope["release"]
    key.verify(bytes.fromhex(envelope["signature"]), encode(data))
    if data["format"] != 3 or data["platform"] != "all" or data["api"] != 7:
        raise ValueError("Unsupported release")
    minimum = data["min_engine"]
    if type(minimum) is not int or not 1 <= minimum <= 0xffffffff:
        raise ValueError("Invalid minimum engine version")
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
    if "windows_ui" in data:
        ui = data["windows_ui"]
        if (not native or ui["files"] != WINDOWS_UI or not 0 < ui["size"] <= MAX_PACKAGE
                or not re.fullmatch("[a-f0-9]{64}", ui["sha256"])):
            raise ValueError("Invalid native Windows launcher")
    for target, app in data.get("desktop", {}).items():
        paths = app["files"]
        if (target not in ("macos-arm64", "macos-x86_64", "linux-x86_64")
                or not 0 < app["revision"] <= data["revision"]
                or not 0 < app["size"] <= MAX_PACKAGE or not re.fullmatch("[a-f0-9]{64}", app["sha256"])
                or len(set(p.lower() for p in paths)) != len(paths)):
            raise ValueError("Invalid desktop release")
        if target == "linux-x86_64":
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
            if path.lower() in seen or not (license_file or re.fullmatch(r"[a-zA-Z0-9_/-]+\.[a-zA-Z0-9_]+", path)):
                raise ValueError("Unsafe file name " + path)
            seen.add(path.lower())
    return data
