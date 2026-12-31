"""Local filesystem fixture for exercising publisher output in test_release."""
import hashlib
import io
import json
import re
import shutil
import traceback
import zipfile
from urllib.parse import urlsplit
from urllib.request import urlopen

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
from manifest import ENGINE, TOOLS_ENGINE, WINDOWS_UI, MAX_PACKAGE, STATE, encode, verify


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
                or not (path.startswith(".mods/") or path in (*TOOLS_ENGINE, STATE))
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


    def destination(path):
        return "tools/" + path if path in ENGINE else "." + path

    changes = {STATE}
    for name, pkg in current["packages"].items():
        if name == "engine" and name not in release["packages"]:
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
    current = verify(state.read_bytes(), key) if state.exists() else None
    url = config["url"]
    try:
        raw = download(url + "/manifest.json", 2 << 20, 4)
        release = verify(raw, key)
        if platform != "windows-x64":
            release["packages"].pop("engine", None)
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
    if active.get("relay_port") == 443:
        host = "wss://k5-dashboard.nikev.fr/relay"
    kept[insert:insert] = [
        b"relay = " + host.encode() + newline,
        b"relay_port = " + str(active.get("relay_port", 4141)).encode() + newline,
    ]
    content = b"".join(kept)
    if content != original:
        tmp = path.with_suffix(".relay.tmp")
        tmp.write_bytes(content)
        tmp.replace(path)
