"""Shared signed mod installer and Windows bootstrap entry point."""

import hashlib
import io
import json
import re
import shutil
import subprocess
import sys
import traceback
import zipfile
from pathlib import Path
from urllib.parse import urlsplit
from urllib.request import urlopen

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

ENGINE = ("game.exe", "SDL3.dll")
TOOLS_ENGINE = tuple("tools/" + name for name in ENGINE)
LAUNCHER = ("tools/update.py", "tools/prepare.py")
STATE = "tools/installed.json"
MAX_PACKAGE = 128 << 20


def encode(obj):
    return json.dumps(obj, sort_keys=True, separators=(",", ":")).encode()


def verify(raw, key, platform="windows-x64"):
    envelope = json.loads(raw)
    if platform != "windows-x64":
        envelope = envelope.get("shared", envelope)
    data = envelope["release"]
    key.verify(bytes.fromhex(envelope["signature"]), encode(data))
    if data["format"] == 2 and data["platform"] == "all" and data["api"] == 7:
        native = set()
    elif data["format"] == 1 and data["platform"] == platform == "windows-x64":
        native = {"engine", "launcher"}
    else:
        raise ValueError("Unsupported release")
    if not 1 <= data.get("relay_port", 4141) <= 65535:
        raise ValueError("Invalid relay port")
    for name in data["mods"]:
        if name in ("engine", "launcher") or not re.fullmatch("[a-z0-9][a-z0-9_-]*", name):
            raise ValueError("Invalid mod id")
    if set(data["packages"]) != native.union(data["mods"]):
        raise ValueError("Incomplete release")
    seen = set()
    for name, pkg in data["packages"].items():
        if not re.fullmatch("[a-f0-9]{64}", pkg["sha256"]) or not 0 < pkg["size"] <= MAX_PACKAGE:
            raise ValueError("Invalid package")
        paths = pkg["files"]
        if name in ("engine", "launcher"):
            if set(paths) != set(ENGINE if name == "engine" else LAUNCHER):
                raise ValueError("Invalid runtime package")
        elif f"mods/{name}/eidos_mod.json" not in paths:
            raise ValueError("Missing mod metadata")
        for path in paths:
            if name not in ("engine", "launcher") and not path.startswith(f"mods/{name}/"):
                raise ValueError("Wrong mod directory")
            if path.lower() in seen or not re.fullmatch(r"[a-zA-Z0-9_/-]+\.[a-zA-Z0-9_]+", path):
                raise ValueError("Unsafe file name " + path)
            seen.add(path.lower())
    return data


def download(url, limit, timeout):
    with urlopen(url, timeout=timeout) as response:
        content = response.read(limit + 1)
    if len(content) > limit:
        raise ValueError("Download too large")
    return content


def recover(root):
    # A journal is visible only after all backups are complete. Recovery is idempotent.
    work = root / "tools/.pending"
    if work.resolve() != work:
        raise ValueError("Invalid staging directory")
    journal = work / "journal"
    if journal.exists():
        for path, existed in json.loads(journal.read_bytes()).items():
            dest = root / path
            if (
                not dest.resolve().is_relative_to(root)
                or dest.resolve() != dest
                or not (path.startswith("mods/") or path in (*ENGINE, *TOOLS_ENGINE, *LAUNCHER, STATE))
            ):
                raise ValueError("Invalid recovery path")
            if existed:
                shutil.copyfile(work / "old" / path, dest)
            else:
                (root / path).unlink(missing_ok=True)
        journal.unlink()
    if work.exists():
        shutil.rmtree(work)


def install(root, current, release, raw, url):
    work = root / "tools/.pending"
    stage = work / "new"
    stage.mkdir(parents=True)
    nested = (root / "tools/game.exe").is_file()

    def destination(path):
        return "tools/" + path if nested and path in ENGINE else path

    changes = {STATE}
    for name, pkg in current["packages"].items():
        if release["platform"] == "all" and name in ("engine", "launcher"):
            continue  # A content update leaves the installed runtime alone.
        if release["packages"].get(name) != pkg:
            changes.update(map(destination, pkg["files"]))
    for name, pkg in release["packages"].items():
        if current["packages"].get(name) == pkg:
            continue
        blob = download(url + "/" + pkg["sha256"] + ".zip", pkg["size"], 30)
        if len(blob) != pkg["size"] or hashlib.sha256(blob).hexdigest() != pkg["sha256"]:
            raise ValueError("Corrupt package " + name)
        with zipfile.ZipFile(io.BytesIO(blob)) as archive:
            if (
                archive.namelist() != pkg["files"]
                or sum(f.file_size for f in archive.infolist()) > MAX_PACKAGE
            ):
                raise ValueError("Invalid package layout")
            for path in pkg["files"]:
                target = stage / destination(path)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(archive.read(path))
                changes.add(destination(path))
    (stage / STATE).parent.mkdir(parents=True, exist_ok=True)
    (stage / STATE).write_bytes(raw)
    backup = {}
    for path in sorted(changes):
        dest = root / path
        if not dest.resolve().is_relative_to(root) or dest.resolve() != dest:
            raise ValueError("Unexpected link " + path)
        backup[path] = dest.exists()
        if dest.exists():
            copy = work / "old" / path
            copy.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(dest, copy)
    (work / "draft").write_bytes(encode(backup))
    (work / "draft").replace(work / "journal")
    for path in backup:
        dest = root / path
        if (stage / path).exists():
            dest.parent.mkdir(parents=True, exist_ok=True)
            (stage / path).replace(dest)
        else:
            dest.unlink(missing_ok=True)
    (work / "journal").unlink()
    shutil.rmtree(work)


def update(root, platform="windows-x64"):
    recover(root)
    config = json.loads((root / "tools/channel.json").read_bytes())
    key = Ed25519PublicKey.from_public_bytes(bytes.fromhex(config["key"]))
    state = root / STATE
    current = verify(state.read_bytes(), key, platform) if state.exists() else None
    url = config["url"]
    try:
        raw = download(url + "/manifest.json", 2 << 20, 4)
        release = verify(raw, key, platform)
        if current is None or release["revision"] > current["revision"]:
            install(root, current or {"packages": {}}, release, raw, url)
            current = release
        (root / "tools/update.log").unlink(missing_ok=True)
    except Exception:
        recover(root)
        if current is None:
            raise
        (root / "tools/update.log").write_text(traceback.format_exc(), encoding="utf-8")
    return current


def configure_relay(root, active):
    # The portable engine reads [network] from --profile-dir before loading mods.
    channel = json.loads((root / "tools/channel.json").read_bytes())
    host = urlsplit(channel["url"]).hostname
    if not host or not re.fullmatch(r"[a-z0-9._:-]{1,63}", host):
        raise ValueError("Invalid public host")
    path = root / "profile/settings.ini"
    path.parent.mkdir(exist_ok=True)
    original = path.read_bytes() if path.exists() else b""
    newline = b"\r\n" if b"\r\n" in original else b"\n"
    lines = original.splitlines(keepends=True)
    network = False
    insert = None
    kept = []
    for line in lines:
        text = line.removeprefix(b"\xef\xbb\xbf").strip().lower()
        if text.startswith(b"["):
            network = text[1:].partition(b"]")[0].strip() == b"network"
        if network and text.partition(b"=")[0].strip() in (b"relay", b"relay_port"):
            continue
        kept.append(line)
        if network:
            insert = len(kept)
    if kept and not kept[-1].endswith(b"\n"):
        kept[-1] += newline
    if insert is None:
        kept.append(b"[network]" + newline)
        insert = len(kept)
    kept[insert:insert] = [
        b"relay = " + host.encode() + newline,
        b"relay_port = " + str(active.get("relay_port", 4141)).encode() + newline,
    ]
    content = b"".join(kept)
    if content != original:
        tmp = path.with_suffix(".relay.tmp")
        tmp.write_bytes(content)
        tmp.replace(path)


if __name__ == "__main__":
    base = Path(__file__).resolve().parents[1]
    try:
        active = update(base)
        configure_relay(base, active)
        paths = ";".join("mods/" + name for name in active["mods"])
        engine = base / "tools/game.exe"
        if not engine.is_file():
            engine = base / "game.exe"
        sys.exit(subprocess.call([str(engine), "--mod", paths, *sys.argv[1:]], cwd=base))
    except Exception:  # noqa: BLE001 - capture startup errors for the windowed bootstrap
        (base / "tools/update.log").write_text(traceback.format_exc(), encoding="utf-8")
        sys.exit(1)
